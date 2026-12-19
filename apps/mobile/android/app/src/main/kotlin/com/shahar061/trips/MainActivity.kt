package com.shahar061.trips

import android.content.ActivityNotFoundException
import android.content.Intent
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private var shareChannel: MethodChannel? = null

    /** Text shared from another app before Dart asked for it (the share that opened the app). */
    private var pendingShare: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        // Opens a downloaded document in the phone's own viewer.
        MethodChannel(messenger, "trips/files").setMethodCallHandler { call, result ->
            if (call.method == "open") {
                val path = call.argument<String>("path")
                result.success(path != null && openFile(File(path), call.argument<String>("mime")))
            } else {
                result.notImplemented()
            }
        }

        // Links shared to the app from TikTok, Instagram or a browser.
        shareChannel = MethodChannel(messenger, "trips/share").also { channel ->
            channel.setMethodCallHandler { call, result ->
                if (call.method == "initial") {
                    result.success(pendingShare)
                    pendingShare = null
                } else {
                    result.notImplemented()
                }
            }
        }
        pendingShare = sharedText(intent)
        // Handled once: a configuration change must not import it again.
        if (pendingShare != null) intent.action = Intent.ACTION_MAIN
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val text = sharedText(intent) ?: return
        shareChannel?.invokeMethod("shared", text)
    }

    private fun sharedText(intent: Intent?): String? {
        if (intent?.action != Intent.ACTION_SEND) return null
        if (intent.type?.startsWith("text/") != true) return null
        return intent.getStringExtra(Intent.EXTRA_TEXT)?.takeIf { it.isNotBlank() }
    }

    private fun openFile(file: File, mime: String?): Boolean {
        if (!file.exists()) return false
        val uri = FileProvider.getUriForFile(this, "$packageName.files", file)
        val view = Intent(Intent.ACTION_VIEW)
            .setDataAndType(uri, mime ?: contentResolver.getType(uri) ?: "*/*")
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        return try {
            startActivity(view)
            true
        } catch (e: ActivityNotFoundException) {
            false
        }
    }
}
