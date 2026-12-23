package com.alexhokl.todo

import android.content.Context
import android.view.MotionEvent
import com.google.android.gms.wearable.CapabilityClient
import com.google.android.gms.wearable.DataClient
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.Node
import com.google.android.gms.wearable.PutDataMapRequest
import com.google.android.gms.wearable.Wearable
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.tasks.await
import kotlinx.coroutines.withTimeout

/**
 * Method channel `com.alexhokl.todo/wear` used by the Dart side:
 *
 * - `isWatch` (both devices): whether this is a Wear OS device, so main.dart
 *   can pick the watch UI.
 * - `listItems(bytes)` (watch): sends a ListItemsRequest to the phone and
 *   returns its reply bytes; fails with `phone_unreachable` when no phone
 *   answers.
 * - `queueCreate({uuid, request})` (watch): stores a CreateItemRequest as a
 *   data item; the Data Layer syncs it to the phone whenever it is reachable.
 * - `pendingCreates()` (watch): the queued requests not yet created, as a
 *   list of `{uuid, request, queuedAt}`.
 *
 * Also streams rotary crown scroll deltas on event channel
 * `com.alexhokl.todo/rotary`.
 */
class WearChannel(private val context: Context, messenger: BinaryMessenger) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private var rotarySink: EventChannel.EventSink? = null

    init {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isWatch" -> result.success(WearPaths.isWatch(context))
                "listItems" -> scope.launch {
                    try {
                        result.success(listItems(call.arguments as ByteArray))
                    } catch (e: PhoneUnreachableException) {
                        result.error(PHONE_UNREACHABLE, e.message, null)
                    } catch (e: Exception) {
                        // A failed request to a connected phone (e.g. its relay
                        // could not reach the server) is reported as such.
                        result.error("relay_failed", e.message, null)
                    }
                }
                "queueCreate" -> scope.launch {
                    try {
                        queueCreate(
                            call.argument<String>("uuid")!!,
                            call.argument<ByteArray>("request")!!,
                        )
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("queue_failed", e.message, null)
                    }
                }
                "pendingCreates" -> scope.launch {
                    try {
                        result.success(pendingCreates())
                    } catch (e: Exception) {
                        result.error("pending_failed", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
        EventChannel(messenger, ROTARY_CHANNEL).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                rotarySink = events
            }

            override fun onCancel(arguments: Any?) {
                rotarySink = null
            }
        })
    }

    /**
     * Forwards a rotary crown event to Dart as a scroll delta in logical
     * pixels (positive scrolls down). Returns whether it was consumed.
     */
    fun onGenericMotionEvent(event: MotionEvent): Boolean {
        val sink = rotarySink ?: return false
        if (event.action != MotionEvent.ACTION_SCROLL ||
            !event.isFromSource(android.view.InputDevice.SOURCE_ROTARY_ENCODER)
        ) {
            return false
        }
        // AXIS_SCROLL is negative when the crown turns clockwise; clockwise
        // scrolls the list down, as in other Wear OS apps.
        val delta = -event.getAxisValue(MotionEvent.AXIS_SCROLL) * ROTARY_PIXELS_PER_UNIT
        sink.success(delta.toDouble())
        return true
    }

    fun dispose() = scope.cancel()

    private suspend fun listItems(request: ByteArray): ByteArray {
        val phone = findPhone() ?: throw PhoneUnreachableException("no phone is reachable")
        return withTimeout(REQUEST_TIMEOUT_MS) {
            Wearable.getMessageClient(context).sendRequest(phone.id, WearPaths.LIST_PATH, request).await()
        }
    }

    /** The reachable node running the relay, preferring one nearby (Bluetooth) over the cloud. */
    private suspend fun findPhone(): Node? {
        val nodes = Wearable.getCapabilityClient(context)
            .getCapability(WearPaths.CAPABILITY, CapabilityClient.FILTER_REACHABLE)
            .await()
            .nodes
            .ifEmpty { Wearable.getNodeClient(context).connectedNodes.await().toSet() }
        return nodes.firstOrNull { it.isNearby } ?: nodes.firstOrNull()
    }

    private suspend fun queueCreate(uuid: String, request: ByteArray) {
        val put = PutDataMapRequest.create(WearPaths.PENDING_PREFIX + uuid).apply {
            dataMap.putString(WearPaths.KEY_UUID, uuid)
            dataMap.putByteArray(WearPaths.KEY_REQUEST, request)
            dataMap.putLong(WearPaths.KEY_QUEUED_AT, System.currentTimeMillis())
        }
        Wearable.getDataClient(context).putDataItem(put.asPutDataRequest().setUrgent()).await()
    }

    private suspend fun pendingCreates(): List<Map<String, Any>> {
        val buffer = Wearable.getDataClient(context)
            .getDataItems(WearPaths.pendingUri, DataClient.FILTER_PREFIX)
            .await()
        try {
            return buffer.mapNotNull { item ->
                val map = DataMapItem.fromDataItem(item).dataMap
                val uuid = map.getString(WearPaths.KEY_UUID) ?: return@mapNotNull null
                val request = map.getByteArray(WearPaths.KEY_REQUEST) ?: return@mapNotNull null
                mapOf(
                    "uuid" to uuid,
                    "request" to request,
                    "queuedAt" to map.getLong(WearPaths.KEY_QUEUED_AT),
                )
            }
        } finally {
            buffer.release()
        }
    }

    private class PhoneUnreachableException(message: String) : Exception(message)

    companion object {
        private const val CHANNEL = "com.alexhokl.todo/wear"
        private const val ROTARY_CHANNEL = "com.alexhokl.todo/rotary"
        private const val PHONE_UNREACHABLE = "phone_unreachable"
        private const val REQUEST_TIMEOUT_MS = 15_000L
        private const val ROTARY_PIXELS_PER_UNIT = 64f
    }
}
