import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../data/privacy.dart';
import '../l10n/l10n.dart';
import 'common.dart';

/// The family view from ZT Privacy: each member who chooses shows their
/// privacy score and how many things are open, never which. Shown when
/// ZT Privacy is on this phone or someone in the circle shows a score.
class PrivacyCard extends ConsumerStatefulWidget {
  const PrivacyCard({
    super.key,
    required this.spaceId,
    required this.members,
    required this.me,
  });

  final String spaceId;
  final List<SpaceMember> members;
  final String? me;

  @override
  ConsumerState<PrivacyCard> createState() => _PrivacyCardState();
}

class _PrivacyCardState extends ConsumerState<PrivacyCard> {
  bool _busy = false;
  bool _refreshed = false;

  Future<void> _toggle(bool on) async {
    final l = context.l;
    final actions = ref.read(privacyShareActionsProvider);
    setState(() => _busy = true);
    try {
      if (on) {
        if (!await actions.show(widget.spaceId) && mounted) {
          showSnack(context, l.privacyNoScore);
        }
      } else {
        await actions.hide(widget.spaceId);
      }
    } on Object {
      if (mounted) showSnack(context, l.couldNotSave);
    }
    if (mounted) setState(() => _busy = false);
  }

  /// Once per visit: a shown score older than ZT Privacy's newest check is
  /// brought up to date.
  void _refresh(MemberPrivacy? mine, PrivacyReading? reading) {
    if (_refreshed || mine == null || reading is! PrivacyScore) return;
    _refreshed = true;
    Future.microtask(() async {
      try {
        await ref
            .read(privacyShareActionsProvider)
            .refresh(widget.spaceId, mine, reading.summary);
      } on Object {
        // Brought up to date on the next visit.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    final reading = ref.watch(localPrivacyProvider).value;
    final shown =
        ref.watch(circlePrivacyProvider(widget.spaceId)).value ?? const {};
    final me = widget.me;
    final mine = me == null ? null : shown[me];
    _refresh(mine, reading);
    final hasApp = reading != null && reading is! NoPrivacyApp;
    final sharing = [
      for (final m in widget.members)
        if (shown[m.userId] case final p?) (m, p),
    ];
    if (!hasApp && sharing.isEmpty) return const SizedBox.shrink();
    final dates = DateFormat.MMMd(l.localeName);
    return Card(
      key: const Key('privacy-card'),
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              leading: const Icon(Icons.shield_outlined),
              title: Text(l.privacyTitle),
              subtitle: Text(l.privacyIntro),
            ),
            for (final (m, p) in sharing)
              ListTile(
                key: Key('privacy-${m.userId}'),
                leading: MemberAvatar(name: m.name),
                title: Text(() {
                  final name = m.name.isEmpty ? l.unnamedMember : m.name;
                  return m.userId == me ? l.youSuffix(name) : name;
                }()),
                subtitle: Text(
                  l.privacyMemberLine(p.score, p.open, dates.format(p.at)),
                ),
              ),
            // Showing mine can always be stopped, even from a phone
            // without ZT Privacy.
            if (me != null && (hasApp || mine != null))
              SwitchListTile(
                key: const Key('privacy-show-mine'),
                title: Text(l.privacyShowMine),
                subtitle: Text(
                  l.privacyShowMineHint,
                  style: theme.textTheme.bodySmall,
                ),
                value: mine != null,
                onChanged: _busy ? null : _toggle,
              ),
          ],
        ),
      ),
    );
  }
}
