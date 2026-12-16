package dev.sagron.zerotrustfamily

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * FlutterFragmentActivity, not FlutterActivity: the biometric prompt
 * (local_auth) needs a FragmentActivity.
 *
 * The activity attaches to the app's one engine ([FamilyApp.engine]) and
 * leaves it running when closed, so location sharing keeps the same Dart
 * code and the same signed-in account.
 *
 * Family circle invite links the app was opened with are kept by the
 * Zero-Trust core's plugin (ZtJoinLinks) until the unlocked app takes them.
 */
class MainActivity : FlutterFragmentActivity() {
    override fun getCachedEngineId(): String {
        FamilyApp.engine(this)
        return FamilyApp.ENGINE_ID
    }

    override fun shouldDestroyEngineWithHost(): Boolean = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Read by lib/data/privacy.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "zt_family/privacy")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "read" -> Thread {
                        val values = PrivacySummaryReader.read(applicationContext)
                        runOnUiThread { result.success(values) }
                    }.start()
                    else -> result.notImplemented()
                }
            }
    }
}
