package dev.sagron.zerotrustfamily

import android.content.Context
import android.net.Uri
import bz.zerotrust.core.ZtSameSigner

/**
 * Reads ZT Privacy's score and how many things are open (never which), for
 * a family circle, shown there only when the member turns it on. ZT
 * Privacy answers only apps signed with its key, and this reads only from
 * the real ZT Privacy: same key, and the answering provider is ZT
 * Privacy's own. Read by lib/data/privacy.dart.
 */
object PrivacySummaryReader {
    private const val PRIVACY = "dev.sagron.zerotrustprivacy"
    private const val AUTHORITY = "$PRIVACY.summary"

    private fun isPrivacy(context: Context): Boolean {
        val pm = context.packageManager
        return try {
            // Same key: Core's one check (exact current signers, false on any error).
            ZtSameSigner.matches(context, PRIVACY) &&
                pm.resolveContentProvider(AUTHORITY, 0)?.packageName == PRIVACY
        } catch (e: RuntimeException) {
            false
        }
    }

    /** Key/value rows, or null when ZT Privacy isn't there or didn't answer. */
    fun read(context: Context): Map<String, String>? {
        if (!isPrivacy(context)) return null
        val values = HashMap<String, String>()
        try {
            context.contentResolver.query(
                Uri.parse("content://$AUTHORITY/summary"), null, null, null, null,
            ).use { cursor ->
                if (cursor == null) return null
                while (cursor.moveToNext()) {
                    val key = cursor.getString(0) ?: continue
                    val value = cursor.getString(1) ?: continue
                    values[key] = value
                }
            }
        } catch (e: RuntimeException) {
            return null
        }
        return values
    }
}
