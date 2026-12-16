import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import 'app/app_gate.dart';
import 'app/family_config.dart';
import 'data/alerts.dart';
import 'data/locations.dart';
import 'l10n/l10n.dart';
import 'location/alerts.dart';
import 'location/drive_store.dart';
import 'location/location_backend.dart';
import 'location/share_channel.dart';
import 'location/share_engine.dart';
import 'location/share_store.dart';

Future<void> main() async {
  // Location sharing runs in this same isolate, also when the Android
  // service starts the app in the background with no screen: the channel
  // listens first (beforeStart, before the account server) and waits for
  // the server below.
  final ready = Completer<void>();
  final store = SecureShareStore();
  final backend = SupabaseLocationBackend();
  final engine = ShareEngine(
    store: store,
    backend: backend,
    drives: SecureDriveStore(),
  );
  final alertStore = SecureAlertStore();
  final alerts = AlertEngine(store: alertStore, backend: backend);
  final share = ShareChannel(engine, alerts: alerts, ready: ready.future);
  await ztRunApp(
    config: familyAppConfig,
    beforeStart: () async {
      // First, before the account server starts.
      share.attach();
      await dotenv.load(fileName: '.env');
    },
    server: () => ZtServer.fromEnv(dotenv.env),
    // Runs once the account server is up: location sharing may start.
    prepare: () {
      ready.complete();
      return const [];
    },
    overrides: [
      ztSpacePolicyProvider.overrideWithValue(familySpacePolicy),
      shareStoreProvider.overrideWithValue(store),
      locationBackendProvider.overrideWithValue(backend),
      shareEngineProvider.overrideWithValue(engine),
      shareServiceProvider.overrideWithValue(share),
      alertStoreProvider.overrideWithValue(alertStore),
    ],
    app: const ZeroTrustFamilyApp(),
  );
}

class ZeroTrustFamilyApp extends ConsumerWidget {
  const ZeroTrustFamilyApp({super.key, this.home = const AppGate()});

  final Widget home;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // An SOS from the tile or the widget shows in the open app at once.
    final service = ref.watch(shareServiceProvider);
    if (service is ShareChannel) {
      service.onChanged = () => ref.read(shareRevisionProvider.notifier).bump();
    }
    return ZtAppFrame(
      // On-device task switcher label; the store name is Zero-Trust Family.
      title: 'ZT Family',
      localizationsDelegates: const [AppL10n.delegate],
      home: home,
    );
  }
}
