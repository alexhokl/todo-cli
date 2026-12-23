package com.alexhokl.todo

import android.util.Log
import com.google.android.gms.tasks.Task
import com.google.android.gms.tasks.TaskCompletionSource
import com.google.android.gms.wearable.DataEvent
import com.google.android.gms.wearable.DataEventBuffer
import com.google.android.gms.wearable.WearableListenerService
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

/**
 * Phone side of the watch relay. Answers list requests from the watch
 * through a headless Dart engine, and hands queued creates to
 * [PendingSyncWorker], which outlives this short-lived bound service and
 * retries while the server is unreachable. Does nothing on the watch, which
 * runs the same APK.
 */
class TodoRelayService : WearableListenerService() {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private var relay: DartRelay? = null

    override fun onRequest(nodeId: String, path: String, request: ByteArray): Task<ByteArray>? {
        if (WearPaths.isWatch(this) || path != WearPaths.LIST_PATH) return null
        val source = TaskCompletionSource<ByteArray>()
        scope.launch {
            try {
                val active = relay ?: DartRelay.start(this@TodoRelayService).also { relay = it }
                source.setResult(active.list(request))
            } catch (e: Exception) {
                Log.w(TAG, "list request from the watch failed", e)
                source.setException(e)
            }
        }
        return source.task
    }

    override fun onDataChanged(events: DataEventBuffer) {
        if (WearPaths.isWatch(this)) return
        val queued = events.any {
            it.type == DataEvent.TYPE_CHANGED &&
                it.dataItem.uri.path.orEmpty().startsWith(WearPaths.PENDING_PREFIX)
        }
        if (queued) PendingSyncWorker.enqueue(this)
    }

    override fun onDestroy() {
        // onDestroy runs on the main thread, as close() requires.
        relay?.close()
        relay = null
        scope.cancel()
        super.onDestroy()
    }

    companion object {
        private const val TAG = "TodoRelayService"
    }
}
