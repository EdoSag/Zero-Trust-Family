import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../data/alerts.dart';
import '../data/family_data.dart';
import '../data/locations.dart';
import '../platform/links.dart';
import '../ui/home_page.dart';
import '../ui/join.dart';
import '../l10n/l10n.dart';
import 'email_links.dart';

/// The shared account gate ([ZtAccountGate]) around Family.
///
/// Family shares places with the people in a circle, which goes through
/// the account, so there is no "Use without an account" here. Signed out,
/// it first says why ([_NeedsAccount]), then shows sign-in. Signed in:
/// unlock with the password or biometrics, recovery key first.
class AppGate extends StatelessWidget {
  const AppGate({super.key});

  @override
  Widget build(BuildContext context) => ZtAccountGate(
    allowLocal: false,
    emailRedirectTo: EmailLinks.confirmed,
    passwordResetRedirectTo: EmailLinks.passwordReset,
    signedOutBuilder: (context, signIn) => _NeedsAccount(signIn: signIn),
    home: (_) => const FamilyHome(),
  );
}

/// Why Family needs an account, before [signIn].
class _NeedsAccount extends StatefulWidget {
  const _NeedsAccount({required this.signIn});

  final Widget signIn;

  @override
  State<_NeedsAccount> createState() => _NeedsAccountState();
}

class _NeedsAccountState extends State<_NeedsAccount> {
  bool _go = false;

  @override
  Widget build(BuildContext context) {
    if (_go) return widget.signIn;
    final l = context.l;
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(ZtSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: ZtBrandMark(app: ZtSuite.family)),
                  const SizedBox(height: ZtSpacing.lg),
                  Text(
                    l.needsAccountTitle,
                    key: const Key('needs-account-title'),
                    style: theme.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ZtSpacing.md),
                  Text(l.needsAccountBody, textAlign: TextAlign.center),
                  const SizedBox(height: ZtSpacing.sm),
                  Text(
                    l.needsAccountOthers,
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ZtSpacing.lg),
                  FilledButton(
                    key: const Key('needs-account-continue'),
                    onPressed: () => setState(() => _go = true),
                    child: Text(l.needsAccountContinue),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Family once unlocked: runs sync for the account's own vault and every
/// circle, and opens invite links the app was started with.
class FamilyHome extends ConsumerStatefulWidget {
  const FamilyHome({super.key});

  @override
  ConsumerState<FamilyHome> createState() => _FamilyHomeState();
}

class _FamilyHomeState extends ConsumerState<FamilyHome> {
  StreamSubscription<void>? _links;
  bool _takingLinks = false;

  @override
  void initState() {
    super.initState();
    _links = IncomingLinks.instance.arrived.listen((_) => _takeLinks());
    WidgetsBinding.instance.addPostFrameCallback((_) => _takeLinks());
  }

  @override
  void dispose() {
    _links?.cancel();
    super.dispose();
  }

  Future<void> _takeLinks() async {
    if (_takingLinks) return;
    _takingLinks = true;
    try {
      // A link can arrive while a join screen is open, so keep taking until
      // none are left.
      // Taking empties the phone's queue, so a home that has closed (the app
      // locked mid-join) must leave the links for the next one.
      while (mounted) {
        final links = await IncomingLinks.instance.take();
        if (links.isEmpty) return;
        for (final link in links) {
          if (!mounted) return;
          await joinCircle(context, ref, initialLink: link);
        }
      }
    } finally {
      _takingLinks = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Sync for the account's own vault (name, waiting joins) and circles.
    ref.watch(ztSyncControllerProvider);
    ref.watch(ztSpacesProvider);
    // A circle this account has been let into stops showing as waiting.
    ref.listen(familyProvider, (_, next) {
      final family = next.value;
      if (family == null || !family.ready) return;
      // Follow circle key changes and departures for location sharing.
      ref.read(shareActionsProvider).refreshPackages().ignore();
      ref.read(alertActionsProvider).refresh().ignore();
      if (family.circles.isEmpty) return;
      ref.read(familyActionsProvider).tidyPending({
        for (final c in family.circles) c.spaceId,
      }).ignore();
    });
    return const HomePage();
  }
}
