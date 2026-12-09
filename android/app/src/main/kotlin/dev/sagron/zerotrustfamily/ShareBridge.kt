package dev.sagron.zerotrustfamily

import android.content.Context
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Channel `zt_family/share` between Dart (`ShareChannel`) and [ShareService].
 *
 * Dart calls `start`, `stop`, `poke`, `notify` (a family alert), `cancel`,
 * and `addSosTile` / `addSosWidget` (which answer `added`, `asked` or
 * `byHand`). The service calls `started`, `fix`, `motion`, `drive` (driving
 * samples), `lowBattery` and `phoneOff`; each answer is a map with `stop`,
 * `locate`, `drive`, `intervalMs`, `wakeAt`, `lowBattery`, `title`, `text`
 * and `channelName`. [SosActivity] calls `sosAll`, answered with
 * `{sos: sent | waiting | off}`.
 */
object ShareBridge {
    var channel: MethodChannel? = null
        private set

    fun attach(context: Context, engine: FlutterEngine) {
        val app = context.applicationContext
        channel = MethodChannel(engine.dartExecutor.binaryMessenger, "zt_family/share").also {
            it.setMethodCallHandler { call, result ->
                when (call.method) {
                    "start" -> {
                        ShareService.start(app)
                        result.success(null)
                    }
                    "stop" -> {
                        ShareService.stop(app)
                        result.success(null)
                    }
                    "poke" -> {
                        ShareService.poke(app)
                        result.success(null)
                    }
                    "notify" -> {
                        AlertNotifier.post(app, call.arguments as? Map<*, *> ?: emptyMap<Any, Any>())
                        result.success(null)
                    }
                    "cancel" -> {
                        val id = (call.argument<Number>("id"))?.toInt()
                        if (id != null) AlertNotifier.cancel(app, id)
                        result.success(null)
                    }
                    "addSosTile" -> SosShortcuts.addTile(app) { result.success(it) }
                    "addSosWidget" -> result.success(SosShortcuts.addWidget(app))
                    else -> result.notImplemented()
                }
            }
        }
    }
}
