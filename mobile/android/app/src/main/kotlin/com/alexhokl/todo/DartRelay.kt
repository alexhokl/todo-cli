package com.alexhokl.todo

import android.content.Context
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.withContext
import kotlin.coroutines.resume
import kotlin.coroutines.resumeWithException

/**
 * Runs the Dart entrypoint `wearRelayMain` in a headless [FlutterEngine] so
 * the phone can call the todo server for the watch while the app is closed.
 * The Dart side reuses ItemService (backend URL from the settings page, TLS
 * rule of GrpcChannelHolder), so no gRPC code is duplicated in Kotlin.
 *
 * Create with [start] and release with [close] on the main thread.
 */
class DartRelay private constructor(
    private val engine: FlutterEngine,
    private val channel: MethodChannel,
    private val ready: CompletableDeferred<Unit>,
) {
    /** Answers a watch list request: ListItemsRequest bytes in, trimmed ListItemsResponse bytes out. */
    suspend fun list(request: ByteArray): ByteArray =
        invoke("list", request) as ByteArray

    /** Creates a queued item; the Dart side skips UUIDs it has already created. */
    suspend fun create(uuid: String, request: ByteArray) {
        invoke("create", mapOf("uuid" to uuid, "request" to request))
    }

    /** Destroys the engine. Call on the main thread. */
    fun close() = engine.destroy()

    private suspend fun invoke(method: String, arguments: Any?): Any? =
        withContext(Dispatchers.Main) {
            // Messages sent before Dart registers its handler would be dropped.
            ready.await()
            suspendCancellableCoroutine { cont ->
                channel.invokeMethod(method, arguments, object : MethodChannel.Result {
                    override fun success(result: Any?) = cont.resume(result)

                    override fun error(code: String, message: String?, details: Any?) =
                        cont.resumeWithException(RelayException("$code: $message"))

                    override fun notImplemented() =
                        cont.resumeWithException(RelayException("$method is not implemented"))
                })
            }
        }

    class RelayException(message: String) : Exception(message)

    companion object {
        private const val CHANNEL = "com.alexhokl.todo/relay"
        private const val ENTRYPOINT = "wearRelayMain"

        suspend fun start(context: Context): DartRelay = withContext(Dispatchers.Main) {
            val appContext = context.applicationContext
            val loader = FlutterInjector.instance().flutterLoader()
            loader.startInitialization(appContext)
            loader.ensureInitializationComplete(appContext, null)

            // Plugins (shared_preferences) are registered automatically.
            val engine = FlutterEngine(appContext)
            val ready = CompletableDeferred<Unit>()
            val channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
            channel.setMethodCallHandler { call, result ->
                if (call.method == "ready") {
                    ready.complete(Unit)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
            engine.dartExecutor.executeDartEntrypoint(
                DartExecutor.DartEntrypoint(loader.findAppBundlePath(), ENTRYPOINT),
            )
            DartRelay(engine, channel, ready)
        }
    }
}
