package com.kafaf.kafaf

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.ExifInterface
import android.net.Uri
import android.provider.MediaStore
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import kotlin.math.max

class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private var cameraFile: File? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val prefs = getSharedPreferences("kafaf", Context.MODE_PRIVATE)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kafaf/platform")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "load" -> result.success(prefs.getString("state", null))
                    "save" -> {
                        prefs.edit().putString("state", call.arguments as String).apply()
                        result.success(null)
                    }
                    "openUrl" -> {
                        try {
                            startActivity(Intent(Intent.ACTION_VIEW,
                                Uri.parse(call.arguments as String)))
                            result.success(null)
                        } catch (e: Exception) { result.error("open", e.message, null) }
                    }
                    "pickImage" -> pickImage(call.arguments as? Boolean ?: false, result)
                    "cacheImage" -> cacheImage(call.arguments as String, result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun pickImage(camera: Boolean, result: MethodChannel.Result) {
        if (pending != null) { result.error("busy", "picker busy", null); return }
        pending = result
        try {
            if (camera) {
                val dir = File(filesDir, "product_images").apply { mkdirs() }
                cameraFile = File(dir, "cam_${System.currentTimeMillis()}.jpg")
                val uri = FileProvider.getUriForFile(
                    this, "$packageName.fileprovider", cameraFile!!)
                val intent = Intent(MediaStore.ACTION_IMAGE_CAPTURE)
                    .putExtra(MediaStore.EXTRA_OUTPUT, uri)
                    .addFlags(Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                        Intent.FLAG_GRANT_READ_URI_PERMISSION)
                startActivityForResult(intent, REQ_CAMERA)
            } else {
                val intent = Intent(Intent.ACTION_PICK,
                    MediaStore.Images.Media.EXTERNAL_CONTENT_URI)
                    .setType("image/*")
                startActivityForResult(intent, REQ_GALLERY)
            }
        } catch (e: Exception) {
            pending = null
            result.error("pick", e.message, null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != REQ_GALLERY && requestCode != REQ_CAMERA) return
        val result = pending ?: return
        pending = null
        if (resultCode != Activity.RESULT_OK) { result.success(null); return }
        Thread {
            try {
                val src: Uri = if (requestCode == REQ_CAMERA)
                    Uri.fromFile(cameraFile) else data!!.data!!
                val path = compressToLocal(src)
                runOnUiThread { result.success(path) }
            } catch (e: Exception) {
                runOnUiThread { result.error("image", e.message, null) }
            }
        }.start()
    }

    private fun compressToLocal(src: Uri): String {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        contentResolver.openInputStream(src).use {
            BitmapFactory.decodeStream(it, null, bounds)
        }
        var sample = 1
        while (max(bounds.outWidth, bounds.outHeight) / (sample * 2) >= 1024) sample *= 2
        val opts = BitmapFactory.Options().apply { inSampleSize = sample }
        var bmp = contentResolver.openInputStream(src).use {
            BitmapFactory.decodeStream(it, null, opts)
        } ?: throw IllegalStateException("cannot decode image")
        val rotation = try {
            contentResolver.openInputStream(src).use { input ->
                when (ExifInterface(input!!).getAttributeInt(
                    ExifInterface.TAG_ORIENTATION, ExifInterface.ORIENTATION_NORMAL)) {
                    ExifInterface.ORIENTATION_ROTATE_90 -> 90f
                    ExifInterface.ORIENTATION_ROTATE_180 -> 180f
                    ExifInterface.ORIENTATION_ROTATE_270 -> 270f
                    else -> 0f
                }
            }
        } catch (_: Exception) { 0f }
        if (rotation != 0f) {
            val m = Matrix().apply { postRotate(rotation) }
            bmp = Bitmap.createBitmap(bmp, 0, 0, bmp.width, bmp.height, m, true)
        }
        val longest = max(bmp.width, bmp.height)
        if (longest > 1024) {
            val scale = 1024f / longest
            bmp = Bitmap.createScaledBitmap(bmp,
                (bmp.width * scale).toInt().coerceAtLeast(1),
                (bmp.height * scale).toInt().coerceAtLeast(1), true)
        }
        val dir = File(filesDir, "product_images").apply { mkdirs() }
        val out = File(dir, "img_${System.currentTimeMillis()}.jpg")
        FileOutputStream(out).use { bmp.compress(Bitmap.CompressFormat.JPEG, 80, it) }
        if (cameraFile != null && cameraFile != out) cameraFile?.delete()
        cameraFile = null
        return out.absolutePath
    }

    // Product-photo cache: download once, keyed by URL hash; a hit
    // returns the local file with no network at all.
    private fun cacheImage(url: String, result: MethodChannel.Result) {
        Thread {
            try {
                val dir = File(filesDir, "image_cache").apply { mkdirs() }
                val hash = java.security.MessageDigest.getInstance("SHA-256")
                    .digest(url.toByteArray()).joinToString("") { "%02x".format(it) }
                val out = File(dir, "$hash.jpg")
                if (!out.exists() || out.length() == 0L) {
                    val conn = java.net.URL(url).openConnection()
                    conn.connectTimeout = 8000; conn.readTimeout = 15000
                    conn.getInputStream().use { input ->
                        FileOutputStream(out).use { input.copyTo(it) }
                    }
                }
                runOnUiThread { result.success(out.absolutePath) }
            } catch (e: Exception) {
                runOnUiThread { result.success(null) }
            }
        }.start()
    }

    companion object {
        private const val REQ_GALLERY = 4101
        private const val REQ_CAMERA = 4102
    }
}
