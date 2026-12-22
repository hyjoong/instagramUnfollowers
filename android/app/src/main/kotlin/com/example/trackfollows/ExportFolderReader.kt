package com.example.trackfollows

import android.content.ContentResolver
import android.net.Uri
import android.provider.DocumentsContract
import java.io.File
import java.util.zip.ZipEntry
import java.util.zip.ZipOutputStream

/**
 * Lists and reads the folder picked with ACTION_OPEN_DOCUMENT_TREE. Which files
 * to use is decided in Dart (lib/export_folder.dart); this class only does the I/O.
 */
class ExportFolderReader(private val resolver: ContentResolver, private val cacheDir: File) {

    fun list(tree: Uri): Map<String, Any?> {
        val rootId = DocumentsContract.getTreeDocumentId(tree)
        val rootName = displayName(tree, rootId)
        val files = mutableListOf<Map<String, Any>>()
        val folders = ArrayDeque<Triple<String, String, Int>>()
        folders.add(Triple(rootId, rootName, 0))
        while (folders.isNotEmpty() && files.size < MAX_FILES) {
            val (id, path, depth) = folders.removeFirst()
            val children = DocumentsContract.buildChildDocumentsUriUsingTree(tree, id)
            resolver.query(children, COLUMNS, null, null, null)?.use { cursor ->
                while (cursor.moveToNext()) {
                    val name = cursor.getString(1) ?: continue
                    if (cursor.getString(2) == DocumentsContract.Document.MIME_TYPE_DIR) {
                        // Photos and chats hold thousands of folders and never contain the lists.
                        if (depth < MAX_DEPTH && name.lowercase() !in SKIPPED) {
                            folders.add(Triple(cursor.getString(0), "$path/$name", depth + 1))
                        }
                    } else if (EXTENSIONS.any { name.lowercase().endsWith(it) }) {
                        files.add(
                            mapOf(
                                "id" to cursor.getString(0),
                                "path" to "$path/$name",
                                "modified" to if (cursor.isNull(3)) 0L else cursor.getLong(3),
                            )
                        )
                    }
                }
            }
        }
        return mapOf("tree" to tree.toString(), "name" to rootName, "files" to files)
    }

    fun zip(tree: Uri, name: String, files: List<Map<String, String>>, emptyPaths: List<String>, copy: Boolean): String {
        val dir = File(cacheDir, "export_folder")
        dir.listFiles()?.forEach { it.delete() }
        dir.mkdirs()
        val output = File(dir, name.replace(Regex("""[/\\:*?"<>|\u0000]"""), "_"))
        if (copy) {
            open(tree, files.first().getValue("id")).use { input -> output.outputStream().use { input.copyTo(it) } }
            return output.path
        }
        ZipOutputStream(output.outputStream().buffered()).use { zip ->
            for (file in files) {
                zip.putNextEntry(ZipEntry(file.getValue("path")))
                open(tree, file.getValue("id")).use { it.copyTo(zip) }
                zip.closeEntry()
            }
            for (path in emptyPaths) {
                zip.putNextEntry(ZipEntry(path))
                zip.closeEntry()
            }
        }
        return output.path
    }

    private fun open(tree: Uri, id: String) =
        resolver.openInputStream(DocumentsContract.buildDocumentUriUsingTree(tree, id))
            ?: throw java.io.FileNotFoundException(id)

    private fun displayName(tree: Uri, id: String): String =
        resolver.query(
            DocumentsContract.buildDocumentUriUsingTree(tree, id),
            arrayOf(DocumentsContract.Document.COLUMN_DISPLAY_NAME), null, null, null,
        )?.use { if (it.moveToFirst()) it.getString(0) else null } ?: "export"

    private companion object {
        const val MAX_DEPTH = 8
        const val MAX_FILES = 20_000
        val SKIPPED = setOf("media", "messages", "__macosx")
        val EXTENSIONS = listOf(".json", ".html", ".zip")
        val COLUMNS = arrayOf(
            DocumentsContract.Document.COLUMN_DOCUMENT_ID,
            DocumentsContract.Document.COLUMN_DISPLAY_NAME,
            DocumentsContract.Document.COLUMN_MIME_TYPE,
            DocumentsContract.Document.COLUMN_LAST_MODIFIED,
        )
    }
}
