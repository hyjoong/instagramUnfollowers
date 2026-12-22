package com.example.trackfollows

import android.app.Activity
import android.app.LocaleManager
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.LocaleList
import android.provider.DocumentsContract
import androidx.core.content.FileProvider
import java.io.File
import kotlin.concurrent.thread
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var folderResult: MethodChannel.Result? = null
    private val folderReader by lazy { ExportFolderReader(contentResolver, cacheDir) }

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

        // Lets people pick the whole unzipped Instagram folder; Dart decides which
        // files in it to use (lib/export_folder.dart).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "trackfollows/export_folder")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "pick" -> pickFolder(result)
                    "zip" -> inBackground(result) {
                        folderReader.zip(
                            Uri.parse(call.argument<String>("tree")),
                            call.argument<String>("name")!!,
                            call.argument<List<Map<String, String>>>("files")!!,
                            call.argument<List<String>>("emptyPaths")!!,
                            call.argument<Boolean>("copy") == true,
                        )
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun pickFolder(result: MethodChannel.Result) {
        folderResult?.success(null)
        folderResult = result
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            intent.putExtra(
                DocumentsContract.EXTRA_INITIAL_URI,
                DocumentsContract.buildDocumentUri("com.android.externalstorage.documents", "primary:Download"),
            )
        }
        try {
            startActivityForResult(intent, PICK_FOLDER)
        } catch (e: ActivityNotFoundException) {
            folderResult = null
            result.error("no_picker", e.message, null)
        }
    }

    @Deprecated("FlutterActivity is not a ComponentActivity, so the result API is not available")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != PICK_FOLDER) {
            @Suppress("DEPRECATION")
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = folderResult ?: return
        folderResult = null
        val tree = data?.data
        if (resultCode != Activity.RESULT_OK || tree == null) {
            result.success(null)
            return
        }
        inBackground(result) { folderReader.list(tree) }
    }

    private fun inBackground(result: MethodChannel.Result, work: () -> Any?) {
        thread {
            val outcome = runCatching(work)
            runOnUiThread {
                outcome.fold(result::success) { result.error("read_failed", it.message, null) }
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
        const val PICK_FOLDER = 7301
    }
}
