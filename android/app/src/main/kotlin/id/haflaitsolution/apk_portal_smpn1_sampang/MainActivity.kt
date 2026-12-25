package id.haflaitsolution.apk_portal_smpn1_sampang

import android.content.ActivityNotFoundException
import android.content.ContentValues
import android.content.Intent
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity : FlutterActivity() {
    companion object {
        private const val FILE_DOWNLOAD_CHANNEL = "id.haflaitsolution.portal/file_download"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, FILE_DOWNLOAD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "saveToDownloads" -> {
                        val bytes = call.argument<ByteArray>("bytes")
                        val fileName = call.argument<String>("fileName")
                        val mimeType = call.argument<String>("mimeType") ?: "application/octet-stream"
                        val subDir = call.argument<String>("subDir")

                        if (bytes == null || fileName.isNullOrBlank()) {
                            result.error("INVALID_ARGS", "bytes and fileName are required", null)
                            return@setMethodCallHandler
                        }

                        try {
                            val saved = saveFileToDownloads(bytes, fileName, mimeType, subDir)
                            result.success(saved)
                        } catch (e: Exception) {
                            result.error("SAVE_FAILED", e.message ?: "Gagal menyimpan berkas", null)
                        }
                    }

                    "openFileUri" -> {
                        val uriString = call.argument<String>("uri")
                        val mimeType = call.argument<String>("mimeType") ?: "*/*"
                        if (uriString.isNullOrBlank()) {
                            result.error("INVALID_ARGS", "uri is required", null)
                            return@setMethodCallHandler
                        }

                        try {
                            val opened = openUri(uriString, mimeType)
                            result.success(opened)
                        } catch (e: ActivityNotFoundException) {
                            result.error("NO_APP", "Tidak ada aplikasi untuk membuka berkas ini.", null)
                        } catch (e: Exception) {
                            result.error("OPEN_FAILED", e.message ?: "Gagal membuka berkas", null)
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun saveFileToDownloads(
        bytes: ByteArray,
        fileName: String,
        mimeType: String,
        subDir: String?
    ): Map<String, String> {
        val cleanName = fileName.replace(Regex("[^A-Za-z0-9._-]"), "_")
        val isImage = mimeType.startsWith("image/")

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val resolver = applicationContext.contentResolver
            val collection = if (isImage) {
                MediaStore.Images.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
            } else {
                MediaStore.Downloads.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
            }

            val baseDir = if (isImage) Environment.DIRECTORY_PICTURES else Environment.DIRECTORY_DOWNLOADS
            val relativePath = if (!subDir.isNullOrBlank()) "$baseDir/$subDir" else baseDir

            val values = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, cleanName)
                put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
                put(MediaStore.MediaColumns.RELATIVE_PATH, relativePath)
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }

            val uri = resolver.insert(collection, values)
                ?: throw IllegalStateException("Gagal membuat entri MediaStore.")

            try {
                resolver.openOutputStream(uri)?.use { out ->
                    out.write(bytes)
                    out.flush()
                } ?: throw IllegalStateException("Gagal membuka stream penyimpanan.")

                values.clear()
                values.put(MediaStore.MediaColumns.IS_PENDING, 0)
                resolver.update(uri, values, null, null)
            } catch (e: Exception) {
                resolver.delete(uri, null, null)
                throw e
            }

            return mapOf(
                "uri" to uri.toString(),
                "fileName" to cleanName,
                "mimeType" to mimeType,
                "location" to relativePath
            )
        }

        // Fallback Android 9 (API 28) ke bawah
        val baseDir = if (isImage) {
            Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES)
        } else {
            Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        }
        val targetDir = if (!subDir.isNullOrBlank()) File(baseDir, subDir) else baseDir
        if (!targetDir.exists()) {
            targetDir.mkdirs()
        }

        var targetFile = File(targetDir, cleanName)
        if (targetFile.exists()) {
            val dotIndex = cleanName.lastIndexOf('.')
            val base = if (dotIndex > 0) cleanName.substring(0, dotIndex) else cleanName
            val ext = if (dotIndex > 0) cleanName.substring(dotIndex) else ""
            targetFile = File(targetDir, "${base}_${System.currentTimeMillis()}$ext")
        }

        FileOutputStream(targetFile).use { out ->
            out.write(bytes)
            out.flush()
        }

        MediaScannerConnection.scanFile(
            applicationContext,
            arrayOf(targetFile.absolutePath),
            arrayOf(mimeType),
            null
        )

        val uri = FileProvider.getUriForFile(
            applicationContext,
            "${applicationContext.packageName}.fileprovider",
            targetFile
        )

        return mapOf(
            "uri" to uri.toString(),
            "fileName" to targetFile.name,
            "mimeType" to mimeType,
            "location" to targetFile.absolutePath
        )
    }

    private fun openUri(uriString: String, mimeType: String): Boolean {
        val uri = Uri.parse(uriString)
        val viewIntent = Intent(Intent.ACTION_VIEW).apply {
            setDataAndType(uri, mimeType)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        startActivity(viewIntent)
        return true
    }
}
