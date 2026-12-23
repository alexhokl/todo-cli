package com.alexhokl.todo

import android.content.Context
import android.content.pm.PackageManager
import android.net.Uri

/**
 * Wearable Data Layer paths and keys shared by the watch and the phone.
 * The watch asks the phone for items with a request on [LIST_PATH], and
 * queues each new item as a data item under [PENDING_PREFIX]<uuid>, which
 * the phone creates on the server and then deletes.
 */
object WearPaths {
    const val LIST_PATH = "/todo/list"
    const val PENDING_PREFIX = "/todo/pending/"
    const val CAPABILITY = "todo_relay"

    /** DataMap key holding the item's UUID. */
    const val KEY_UUID = "uuid"

    /** DataMap key holding the serialized CreateItemRequest. */
    const val KEY_REQUEST = "request"

    /** DataMap key holding when the watch queued the item (epoch ms). */
    const val KEY_QUEUED_AT = "queued_at"

    /** Matches every pending data item, on any node, with FILTER_PREFIX. */
    val pendingUri: Uri = Uri.Builder().scheme("wear").path(PENDING_PREFIX).build()

    fun isWatch(context: Context): Boolean =
        context.packageManager.hasSystemFeature(PackageManager.FEATURE_WATCH)
}
