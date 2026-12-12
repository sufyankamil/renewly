package com.sufyankamil.renewly

import android.net.Uri
import com.google.android.gms.tasks.Tasks
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val ocrExecutor = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "renewly/ocr")
            .setMethodCallHandler { call, result ->
                if (call.method != "readText") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val paths = call.argument<List<String>>("paths").orEmpty()
                ocrExecutor.execute {
                    val text = readText(paths)
                    runOnUiThread { result.success(text) }
                }
            }
    }

    /** Reads every page with ML Kit, on the device. Unreadable pages are skipped; the text is never logged. */
    private fun readText(paths: List<String>): String {
        val recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
        try {
            return paths.mapNotNull { path ->
                try {
                    val image = InputImage.fromFilePath(this, Uri.fromFile(File(path)))
                    Tasks.await(recognizer.process(image)).text.trim().ifEmpty { null }
                } catch (_: Exception) {
                    null
                }
            }.joinToString("\n\n")
        } finally {
            recognizer.close()
        }
    }

    override fun onDestroy() {
        ocrExecutor.shutdown()
        super.onDestroy()
    }
}
