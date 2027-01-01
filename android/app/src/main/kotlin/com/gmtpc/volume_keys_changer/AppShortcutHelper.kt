package com.gmtpc.volume_keys_changer

import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.Drawable
import android.util.Base64
import java.io.ByteArrayOutputStream

object AppShortcutHelper {
    fun getInstalledApps(context: Context): List<Map<String, String>> {
        val pm = context.packageManager
        val intent = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_LAUNCHER)
        }
        val resolveList = pm.queryIntentActivities(intent, 0)
        val seen = HashSet<String>()
        val result = mutableListOf<Map<String, String>>()

        for (info in resolveList) {
            val pkg = info.activityInfo?.packageName ?: continue
            if (!seen.add(pkg)) continue
            val label = info.loadLabel(pm)?.toString().orEmpty().ifBlank { pkg }
            val iconBase64 = try {
                drawableToBase64(info.loadIcon(pm))
            } catch (_: Exception) {
                ""
            }
            result.add(
                mapOf(
                    "packageName" to pkg,
                    "label" to label,
                    "iconBase64" to iconBase64,
                ),
            )
        }
        result.sortBy { it["label"]?.lowercase().orEmpty() }
        return result
    }

    private fun drawableToBase64(drawable: Drawable): String {
        val size = 64
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        drawable.setBounds(0, 0, size, size)
        drawable.draw(canvas)
        val stream = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 85, stream)
        bitmap.recycle()
        return Base64.encodeToString(stream.toByteArray(), Base64.NO_WRAP)
    }
}
