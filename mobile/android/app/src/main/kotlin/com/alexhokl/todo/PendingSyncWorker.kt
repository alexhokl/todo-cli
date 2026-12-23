package com.alexhokl.todo

import android.content.Context
import android.util.Log
import androidx.work.BackoffPolicy
import androidx.work.Constraints
import androidx.work.CoroutineWorker
import androidx.work.ExistingWorkPolicy
import androidx.work.NetworkType
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import com.google.android.gms.wearable.DataClient
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.Wearable
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.tasks.await
import kotlinx.coroutines.withContext
import java.util.concurrent.TimeUnit

/**
 * Creates on the server every item the watch has queued under
 * [WearPaths.PENDING_PREFIX], then deletes its data item, which also clears
 * it on the watch. Runs on the phone whenever the watch queues an item, and
 * retries with backoff while any create fails (server down, no Tailscale).
 * A data item delivered again after a crash between create and delete is
 * skipped by the Dart relay, which remembers the UUIDs it has created.
 */
class PendingSyncWorker(context: Context, params: WorkerParameters) :
    CoroutineWorker(context, params) {

    override suspend fun doWork(): Result {
        val dataClient = Wearable.getDataClient(applicationContext)
        val pending = readPending(dataClient)
        if (pending.isEmpty()) return Result.success()

        val relay = DartRelay.start(applicationContext)
        var failed = false
        try {
            for (item in pending) {
                try {
                    relay.create(item.uuid, item.request)
                    dataClient.deleteDataItems(item.uri).await()
                } catch (e: Exception) {
                    Log.w(TAG, "failed to create queued item ${item.uuid}", e)
                    failed = true
                }
            }
        } finally {
            withContext(Dispatchers.Main) { relay.close() }
        }
        return if (failed) Result.retry() else Result.success()
    }

    private data class Pending(val uri: android.net.Uri, val uuid: String, val request: ByteArray)

    private suspend fun readPending(dataClient: DataClient): List<Pending> {
        val buffer = dataClient.getDataItems(WearPaths.pendingUri, DataClient.FILTER_PREFIX).await()
        try {
            return buffer.mapNotNull { item ->
                val map = DataMapItem.fromDataItem(item).dataMap
                val uuid = map.getString(WearPaths.KEY_UUID)
                val request = map.getByteArray(WearPaths.KEY_REQUEST)
                if (uuid == null || request == null) null else Pending(item.uri, uuid, request)
            }
        } finally {
            buffer.release()
        }
    }

    companion object {
        private const val TAG = "PendingSyncWorker"
        private const val WORK_NAME = "todo_wear_pending_sync"

        /** Runs the sync once the phone has a network; a run already queued is followed by this one. */
        fun enqueue(context: Context) {
            val request = OneTimeWorkRequestBuilder<PendingSyncWorker>()
                .setConstraints(
                    Constraints.Builder().setRequiredNetworkType(NetworkType.CONNECTED).build(),
                )
                .setBackoffCriteria(BackoffPolicy.EXPONENTIAL, 30, TimeUnit.SECONDS)
                .build()
            WorkManager.getInstance(context)
                .enqueueUniqueWork(WORK_NAME, ExistingWorkPolicy.APPEND_OR_REPLACE, request)
        }
    }
}
