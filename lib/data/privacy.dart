import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import 'family_data.dart';
import 'places.dart';

/// ZT Privacy's score and how many things it points out on this phone,
/// never which ones. Read from ZT Privacy on this phone only.
@immutable
class PrivacySummary {
  const PrivacySummary({
    required this.score,
    required this.open,
    required this.checkedAt,
  });

  final int score;
  final int open;

  /// When ZT Privacy last worked the score out.
  final DateTime checkedAt;

  /// From ZT Privacy's key/value answer; null when it has no score yet.
  static PrivacySummary? fromValues(Map<Object?, Object?> values) {
    final score = int.tryParse('${values['score']}');
    final open = int.tryParse('${values['open']}');
    final at = int.tryParse('${values['checked_at']}');
    if (score == null || open == null || at == null) return null;
    if (score < 0 || score > 100 || open < 0) return null;
    return PrivacySummary(
      score: score,
      open: open,
      checkedAt: DateTime.fromMillisecondsSinceEpoch(at),
    );
  }
}

/// ZT Privacy on this phone: not there (or signed with another key), there
/// without a score yet, or its score.
sealed class PrivacyReading {
  const PrivacyReading();
}

final class NoPrivacyApp extends PrivacyReading {
  const NoPrivacyApp();
}

final class NoPrivacyScore extends PrivacyReading {
  const NoPrivacyScore();
}

final class PrivacyScore extends PrivacyReading {
  const PrivacyScore(this.summary);
  final PrivacySummary summary;
}

abstract interface class PrivacyReader {
  Future<PrivacyReading> read();
}

/// The Android side (`PrivacySummaryReader.kt`).
class ChannelPrivacyReader implements PrivacyReader {
  const ChannelPrivacyReader();

  static const _channel = MethodChannel('zt_family/privacy');

  @override
  Future<PrivacyReading> read() async {
    try {
      final values = await _channel.invokeMethod<Map<Object?, Object?>>('read');
      if (values == null) return const NoPrivacyApp();
      final summary = PrivacySummary.fromValues(values);
      return summary == null ? const NoPrivacyScore() : PrivacyScore(summary);
    } on MissingPluginException {
      return const NoPrivacyApp();
    } on PlatformException {
      return const NoPrivacyApp();
    }
  }
}

final privacyReaderProvider = Provider<PrivacyReader>(
  (ref) => const ChannelPrivacyReader(),
);

/// ZT Privacy's reading on this phone, read once per open of a circle.
final localPrivacyProvider = FutureProvider.autoDispose<PrivacyReading>(
  (ref) => ref.watch(privacyReaderProvider).read(),
);

/// What a member shows the circle: the score, how many things are open,
/// and when ZT Privacy checked. Nothing else.
@immutable
class MemberPrivacy {
  const MemberPrivacy({
    required this.userId,
    required this.score,
    required this.open,
    required this.at,
  });

  final String userId;
  final int score;
  final int open;
  final DateTime at;
}

/// A member's privacy score in the circle, an item only that member can
/// write: `family.me/<user id>/privacy`. Deleting it stops showing it.
abstract final class PrivacyItem {
  static const kind = 'family.privacy';
  static const _prefix = 'family.me/';

  static String itemId(String userId) => '$_prefix$userId/privacy';

  static Map<String, Object?> toJson(PrivacySummary s) => {
    'kind': kind,
    'score': s.score,
    'open': s.open,
    'at': s.checkedAt.toUtc().toIso8601String(),
  };

  /// User id → what they show, for every member's item in [items].
  static Map<String, MemberPrivacy> readAll(Iterable<LocalItem> items) {
    final out = <String, MemberPrivacy>{};
    for (final item in items) {
      if (item.deleted || !item.itemId.startsWith(_prefix)) continue;
      final rest = item.itemId.substring(_prefix.length).split('/');
      if (rest.length != 2 || rest[1] != 'privacy' || rest[0].isEmpty) {
        continue;
      }
      final json = item.json;
      if (json == null || json['kind'] != kind) continue;
      final score = json['score'];
      final open = json['open'];
      final at = DateTime.tryParse('${json['at']}');
      if (score is! int || open is! int || at == null) continue;
      if (score < 0 || score > 100 || open < 0) continue;
      out[rest[0]] = MemberPrivacy(
        userId: rest[0],
        score: score,
        open: open,
        at: at.toLocal(),
      );
    }
    return out;
  }
}

/// The members of a circle who show their privacy score, by user id.
final circlePrivacyProvider = FutureProvider.autoDispose
    .family<Map<String, MemberPrivacy>, String>((ref, spaceId) async {
      ref.watch(familyRevisionProvider);
      ref.watch(ztSpacesProvider);
      final space = spaceOf(ref, spaceId);
      if (space == null) return const {};
      return PrivacyItem.readAll(await space.store.all());
    });

/// Showing this account's privacy score in a circle, or not.
class PrivacyShareActions {
  PrivacyShareActions(this.ref);
  final Ref ref;

  String get _me {
    final me = ref.read(myUserIdProvider);
    if (me == null) throw StateError('Not signed in');
    return me;
  }

  /// Shows ZT Privacy's score in [spaceId]. False when ZT Privacy has no
  /// score on this phone yet.
  Future<bool> show(String spaceId) async {
    final reading = await ref.read(privacyReaderProvider).read();
    if (reading is! PrivacyScore) return false;
    await _save(spaceId, reading.summary);
    return true;
  }

  Future<void> hide(String spaceId) async {
    await ref
        .read(ztSpacesProvider.notifier)
        .delete(spaceId, PrivacyItem.itemId(_me));
    ref.read(familyRevisionProvider.notifier).bump();
  }

  /// Brings the score shown in [spaceId] up to date, when it is shown and
  /// ZT Privacy has checked since.
  Future<void> refresh(
    String spaceId,
    MemberPrivacy shown,
    PrivacySummary now,
  ) async {
    if (!needsRefresh(shown, now)) return;
    await _save(spaceId, now);
  }

  /// ZT Privacy checked after the score shown was written.
  static bool needsRefresh(MemberPrivacy shown, PrivacySummary now) =>
      now.checkedAt.isAfter(shown.at);

  Future<void> _save(String spaceId, PrivacySummary s) async {
    await ref
        .read(ztSpacesProvider.notifier)
        .save(spaceId, PrivacyItem.itemId(_me), PrivacyItem.toJson(s));
    ref.read(familyRevisionProvider.notifier).bump();
  }
}

final privacyShareActionsProvider = Provider<PrivacyShareActions>(
  PrivacyShareActions.new,
);
