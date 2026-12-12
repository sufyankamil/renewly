package com.sufyankamil.renewly

import android.content.Intent
import android.content.IntentSender
import android.net.Uri
import com.google.android.gms.auth.api.identity.AuthorizationRequest
import com.google.android.gms.auth.api.identity.AuthorizationResult
import com.google.android.gms.auth.api.identity.Identity
import com.google.android.gms.common.api.ApiException
import com.google.android.gms.common.api.Scope
import com.google.android.gms.tasks.Tasks
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

// A FragmentActivity so local_auth can show the biometric prompt (App lock, #76).
class MainActivity : FlutterFragmentActivity() {
    private val ocrExecutor = Executors.newSingleThreadExecutor()

    /** The Drive token request waiting for the consent screen to close. */
    private var pendingDriveToken: MethodChannel.Result? = null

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
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "renewly/google_drive")
            .setMethodCallHandler { call, result ->
                if (call.method == "accessToken") driveToken(result) else result.notImplemented()
            }
    }

    /**
     * A Google Drive token limited to the app's hidden folder (`drive.appdata`, #65). The
     * first time, Google shows its consent screen; after that the token comes back directly.
     */
    private fun driveToken(result: MethodChannel.Result) {
        if (pendingDriveToken != null) {
            result.error("busy", null, null)
            return
        }
        val request = AuthorizationRequest.builder()
            .setRequestedScopes(listOf(Scope(DRIVE_APPDATA)))
            .build()
        Identity.getAuthorizationClient(this).authorize(request)
            .addOnSuccessListener { authorization ->
                val intent = authorization.pendingIntent
                if (authorization.hasResolution() && intent != null) {
                    pendingDriveToken = result
                    try {
                        startIntentSenderForResult(
                            intent.intentSender, DRIVE_CONSENT, null, 0, 0, 0, null,
                        )
                    } catch (_: IntentSender.SendIntentException) {
                        pendingDriveToken = null
                        result.error("failed", null, null)
                    }
                } else {
                    reply(result, authorization)
                }
            }
            .addOnFailureListener { result.error("failed", null, null) }
    }

    @Deprecated("Needed for startIntentSenderForResult")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != DRIVE_CONSENT) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = pendingDriveToken ?: return
        pendingDriveToken = null
        try {
            reply(result, Identity.getAuthorizationClient(this).getAuthorizationResultFromIntent(data))
        } catch (_: ApiException) {
            result.error("denied", null, null)
        }
    }

    private fun reply(result: MethodChannel.Result, authorization: AuthorizationResult) {
        val token = authorization.accessToken
        if (token.isNullOrEmpty()) result.error("denied", null, null) else result.success(token)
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

    private companion object {
        const val DRIVE_APPDATA = "https://www.googleapis.com/auth/drive.appdata"
        const val DRIVE_CONSENT = 4207
    }

    override fun onDestroy() {
        ocrExecutor.shutdown()
        super.onDestroy()
    }
}
