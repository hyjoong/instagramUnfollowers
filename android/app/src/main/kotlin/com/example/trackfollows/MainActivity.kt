package com.example.trackfollows

import android.app.LocaleManager
import android.content.Intent
import android.os.Build
import android.os.LocaleList
import androidx.core.content.FileProvider
import java.io.File
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Keeps the Android 13+ per-app language (Settings › Apps › Language)
        // in step with the language picked inside the app.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "trackfollows/app_locale")
            .setMethodCallHandler { call, result ->
                if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
                    result.success(null)
                    return@setMethodCallHandler
                }
                val localeManager = getSystemService(LocaleManager::class.java)
                when (call.method) {
                    "get" -> {
                        val locales = localeManager.applicationLocales
                        result.success(if (locales.isEmpty) null else locales[0].toLanguageTag())
                    }
                    "set" -> {
                        val code = call.arguments as String?
                        localeManager.applicationLocales =
                            if (code == null) LocaleList.getEmptyLocaleList()
                            else LocaleList.forLanguageTags(code)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        // Opens Instagram's story composer with the year-in-review card as the
        // background (Meta "Sharing to Stories"). Returns false when there is no
        // app ID or Instagram is not installed, so Dart falls back to the share sheet.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "trackfollows/instagram_story")
            .setMethodCallHandler { call, result ->
                if (call.method != "share") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val image = call.argument<ByteArray>("image")
                val appId = call.argument<String>("appId")
                if (image == null || appId.isNullOrEmpty()) {
                    result.success(false)
                    return@setMethodCallHandler
                }
                try {
                    result.success(shareToInstagramStory(image, appId))
                } catch (e: Exception) {
                    result.success(false)
                }
            }
    }

    private fun shareToInstagramStory(image: ByteArray, appId: String): Boolean {
        val dir = File(cacheDir, "recap_story").apply { mkdirs() }
        val file = File(dir, "story.png")
        file.writeBytes(image)
        val uri = FileProvider.getUriForFile(this, "$packageName.recapstory", file)
        val intent = Intent("com.instagram.share.ADD_TO_STORY").apply {
            putExtra("source_application", appId)
            setDataAndType(uri, "image/png")
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            setPackage(INSTAGRAM_PACKAGE)
        }
        if (intent.resolveActivity(packageManager) == null) return false
        grantUriPermission(INSTAGRAM_PACKAGE, uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
        startActivity(intent)
        return true
    }

    private companion object {
        const val INSTAGRAM_PACKAGE = "com.instagram.android"
    }
}
