package com.neutronbinary.androidassistant.kit.sharing

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.ExifInterface
import android.net.Uri
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import com.neutronbinary.androidassistant.kit.privacy.BoundedSharedText
import com.neutronbinary.androidassistant.kit.privacy.SharedImageDescriptor
import com.neutronbinary.androidassistant.kit.privacy.SharedImagePolicy
import com.neutronbinary.androidassistant.kit.privacy.SharedImageValidation
import com.neutronbinary.androidassistant.kit.privacy.SharedTextPolicy
import java.io.ByteArrayInputStream
import java.io.ByteArrayOutputStream
import java.io.Closeable
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.tasks.await
import kotlinx.coroutines.withContext
import android.os.SystemClock

data class OnDeviceOcrResult(
    val text: BoundedSharedText,
    val durationMillis: Long,
)

class SharedImageRejected(val reason: SharedImageValidation) : IllegalArgumentException("Shared image is outside supported bounds")

class OnDevicePuzzleOcr(context: Context) : Closeable {
    private val contentResolver = context.applicationContext.contentResolver
    private val recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)

    suspend fun recognize(uri: Uri): OnDeviceOcrResult = withContext(Dispatchers.IO) {
        require(uri.scheme == "content") { "Only user-shared content URIs are accepted" }
        val bytes = contentResolver.openInputStream(uri)?.use(::readBounded)
            ?: throw SharedContentRejected("The shared image could not be opened")

        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(bytes, 0, bytes.size, bounds)
        val validation = SharedImagePolicy.validate(
            SharedImageDescriptor(bytes.size.toLong(), bounds.outWidth, bounds.outHeight),
        )
        if (validation != SharedImageValidation.Valid) throw SharedImageRejected(validation)

        val bitmap = BitmapFactory.decodeByteArray(
            bytes,
            0,
            bytes.size,
            BitmapFactory.Options().apply { inPreferredConfig = Bitmap.Config.ARGB_8888 },
        ) ?: throw SharedContentRejected("The shared image could not be decoded")
        val oriented = orient(bitmap, bytes)
        val start = SystemClock.elapsedRealtime()
        val result = recognizer.process(InputImage.fromBitmap(oriented, 0)).await()
        val duration = (SystemClock.elapsedRealtime() - start).coerceAtLeast(0)
        OnDeviceOcrResult(SharedTextPolicy.boundAndRedact(result.text), duration)
    }

    override fun close() {
        recognizer.close()
    }

    private fun readBounded(input: java.io.InputStream): ByteArray {
        val output = ByteArrayOutputStream()
        val buffer = ByteArray(DEFAULT_BUFFER_SIZE)
        while (true) {
            val count = input.read(buffer)
            if (count < 0) break
            if (output.size().toLong() + count > SharedImagePolicy.maximumBytes) {
                throw SharedImageRejected(SharedImageValidation.TooLarge)
            }
            output.write(buffer, 0, count)
        }
        if (output.size() == 0) throw SharedImageRejected(SharedImageValidation.Empty)
        return output.toByteArray()
    }

    private fun orient(bitmap: Bitmap, encoded: ByteArray): Bitmap {
        val orientation = try {
            ExifInterface(ByteArrayInputStream(encoded))
                .getAttributeInt(ExifInterface.TAG_ORIENTATION, ExifInterface.ORIENTATION_NORMAL)
        } catch (_: Exception) {
            ExifInterface.ORIENTATION_NORMAL
        }
        val matrix = Matrix()
        when (orientation) {
            ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> matrix.setScale(-1f, 1f)
            ExifInterface.ORIENTATION_ROTATE_180 -> matrix.setRotate(180f)
            ExifInterface.ORIENTATION_FLIP_VERTICAL -> matrix.setScale(1f, -1f)
            ExifInterface.ORIENTATION_TRANSPOSE -> {
                matrix.setRotate(90f)
                matrix.postScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_ROTATE_90 -> matrix.setRotate(90f)
            ExifInterface.ORIENTATION_TRANSVERSE -> {
                matrix.setRotate(-90f)
                matrix.postScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_ROTATE_270 -> matrix.setRotate(270f)
            else -> return bitmap
        }
        return Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, bitmap.height, matrix, true)
    }
}