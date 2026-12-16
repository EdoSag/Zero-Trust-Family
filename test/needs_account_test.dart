import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_trust_core/testing.dart';
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_family/app/app_gate.dart';
import 'package:zerotrust_family/app/family_config.dart';
import 'package:zerotrust_family/l10n/l10n.dart';

/// Signed out, Family first says why it needs an account (sharing places
/// with a circle goes through it), then shows sign-in. It never offers to
/// be used without one.
void main() {
  for (final locale in ZtLanguages.supported) {
    testWidgets('signed out: why an account, then sign-in ($locale)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ztAppConfigProvider.overrideWithValue(familyAppConfig),
            ztPreferencesStoreProvider.overrideWithValue(
              InMemoryPreferencesStore(),
            ),
            accountServiceProvider.overrideWith(
              (ref) => AccountService(FakeAccountBackendWithEvents()),
            ),
            ztLocalVaultProvider.overrideWithValue(
              LocalVault(
                keyStore: InMemoryLocalVaultKeyStore(),
                params: const KdfParams(iterations: 1000),
              ),
            ),
          ],
          child: MaterialApp(
            theme: ZtTheme.light(accent: familyAppConfig.accent),
            locale: locale,
            supportedLocales: ZtLanguages.supported,
            localizationsDelegates: const [
              AppL10n.delegate,
              ...ZtLanguages.delegates,
            ],
            home: const AppGate(),
          ),
        ),
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('needs-account-title')), findsOneWidget);
      expect(find.byType(ZtSignInScreen), findsNothing);
      await tester.tap(find.byKey(const Key('needs-account-continue')));
      await tester.pumpAndSettle();
      expect(find.byType(ZtSignInScreen), findsOneWidget);
      expect(find.byKey(const Key('needs-account-title')), findsNothing);
      final l = ZtL10n.of(tester.element(find.byType(ZtSignInScreen)));
      expect(find.text(l.useWithoutAccount), findsNothing);
    });
  }
}
