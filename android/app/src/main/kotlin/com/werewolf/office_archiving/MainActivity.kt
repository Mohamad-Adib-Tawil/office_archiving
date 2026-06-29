package com.werewolf.office_archiving

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.werewolf.office_archiving/open_file"
    private var pendingUri: Uri? = null
    private var methodChannel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleIntent(intent)
        // التطبيق يعمل بالفعل → ادفع الملف فوراً إلى Flutter.
        dispatchPendingAsOpenFile()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                // الإقلاع البارد: Dart يسحب الملف الأولي.
                "getInitialFile" -> result.success(consumePendingPath())
                else -> result.notImplemented()
            }
        }
    }

    private fun handleIntent(intent: Intent?) {
        if (intent?.action == Intent.ACTION_VIEW) {
            pendingUri = intent.data
        }
    }

    /** ينسخ الـ URI المعلّق إلى الكاش ويعيد المسار المطلق (أو null). */
    private fun consumePendingPath(): String? {
        val uri = pendingUri ?: return null
        return try {
            val path = copyUriToCache(uri)
            pendingUri = null
            path
        } catch (e: Exception) {
            pendingUri = null
            null
        }
    }

    private fun dispatchPendingAsOpenFile() {
        val path = consumePendingPath() ?: return
        methodChannel?.invokeMethod("openFile", path)
    }

    private fun copyUriToCache(uri: Uri): String {
        val resolver = applicationContext.contentResolver
        val name = getDisplayName(uri) ?: ("opened_" + System.currentTimeMillis())
        val dir = File(cacheDir, "received")
        if (!dir.exists()) dir.mkdirs()
        val outFile = File(dir, name)

        resolver.openInputStream(uri).use { input ->
            FileOutputStream(outFile).use { output ->
                if (input != null) {
                    input.copyTo(output)
                }
            }
        }
        return outFile.absolutePath
    }

    private fun getDisplayName(uri: Uri): String? {
        val resolver = applicationContext.contentResolver
        val cursor = resolver.query(uri, null, null, null, null) ?: return uri.lastPathSegment
        cursor.use {
            val nameIndex = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
            if (nameIndex != -1 && cursor.moveToFirst()) {
                return cursor.getString(nameIndex)
            }
        }
        return uri.lastPathSegment
    }
}
