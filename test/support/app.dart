import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_family/app/family_config.dart';
import 'package:zerotrust_family/data/family_data.dart';
import 'package:zerotrust_family/data/alerts.dart';
import 'package:zerotrust_family/data/history.dart';
import 'package:zerotrust_family/data/hub.dart';
import 'package:zerotrust_family/data/locations.dart';
import 'package:zerotrust_family/data/places.dart';
import 'package:zerotrust_family/data/privacy.dart';
import 'package:zerotrust_family/data/reminders.dart';
import 'package:zerotrust_family/l10n/l10n.dart';
import 'package:zerotrust_family/location/alerts.dart';
import 'package:zerotrust_family/location/drive.dart';
import 'package:zerotrust_family/location/reminders.dart';
import 'package:zerotrust_family/location/timeline.dart';
import 'package:zerotrust_family/location/location_backend.dart';
import 'package:zerotrust_family/location/share_store.dart';
import 'package:zerotrust_family/location/trip_share.dart';
import 'package:zerotrust_family/model/circle.dart';
import 'package:zerotrust_family/model/family_hub.dart';
import 'package:zt_places/zt_places.dart';
import 'package:zt_sharing_ui/zt_sharing_ui.dart';

import 'phone.dart';

/// A member as the circle's encrypted list holds them.
Future<SpaceMember> member(
  String userId,
  String name, {
  SpaceRole role = SpaceRole.member,
  int seed = 1,
}) async => SpaceMember(
  userId: userId,
  name: name,
  identity: (await ZtIdentity.fromDek(dek(seed))).public,
  role: role,
);

CircleData circleOf(
  String id,
  String? name,
  List<SpaceMember> members, {
  bool isAdmin = true,
}) => CircleData(
  spaceId: id,
  circle: name == null ? null : Circle(name: name),
  members: sortMembers(members),
  isAdmin: isAdmin,
);

/// Records what the screens ask for instead of talking to a server.
class FakeActions extends FamilyActions {
  FakeActions(super.ref);

  final created = <(String name, String myName)>[];
  final renamed = <(String spaceId, String name)>[];
  final forgotten = <String>[];

  @override
  Future<String> createCircle({
    required String name,
    required String myName,
  }) async {
    created.add((Circle.cleanName(name)!, myName));
    return 'new-circle';
  }

  @override
  Future<void> renameCircle(String spaceId, String name) async =>
      renamed.add((spaceId, Circle.cleanName(name)!));

  @override
  Future<void> forgetJoin(String spaceId) async => forgotten.add(spaceId);

  @override
  Future<void> rememberJoin(String spaceId) async {}

  @override
  Future<void> tidyPending(Set<String> joined) async {}
}

class _MemoryName extends ZtSharingName {
  _MemoryName(super.ref);
  String name = '';
  @override
  Future<String> read() async => name;
  @override
  Future<void> save(String name) async => this.name = name;
}

late FakeActions actions;
late FakeShareActions shareActions;
late InMemoryAlertStore alertStore;
late FakePlaceActions placeActions;
late FakeAlertActions alertActions;
late InMemoryLocationServer locationServer;

class FakePlaceActions extends PlaceActions {
  FakePlaceActions(super.ref);
  final saved = <(String, ZtPlace)>[];
  final removed = <(String, String)>[];

  @override
  Future<bool> save(String spaceId, ZtPlace place) async {
    saved.add((spaceId, place));
    return true;
  }

  @override
  Future<void> remove(String spaceId, String placeId) async =>
      removed.add((spaceId, placeId));
}

/// Keeps the alert store in step without a real circle key.
class FakeAlertActions extends AlertActions {
  FakeAlertActions(super.ref);

  Future<void> _set(AlertState state) async {
    await alertStore.save(state);
    ref.read(alertRevisionProvider.notifier).bump();
  }

  AlertState get _now =>
      alertStore.state ?? AlertState(userId: ref.read(myUserIdProvider)!);

  @override
  Future<bool> enable(String spaceId) async {
    await _set(
      _now.copyWith(
        circles: {
          ..._now.circles,
          spaceId: AlertCircle(spaceId: spaceId, cursor: DateTime.now()),
        },
      ),
    );
    return true;
  }

  @override
  Future<void> disable(String spaceId) async =>
      _set(_now.copyWith(circles: {..._now.circles}..remove(spaceId)));

  @override
  Future<void> refresh() async {}
}

late FakeShareService shareService;

/// The Android service, as the share card sees it.
class FakeShareService implements ShareServiceControl {
  FakeShareService({
    this.granted = const SharePermissions(
      location: true,
      background: true,
      notifications: true,
    ),
  });

  SharePermissions granted;
  int requests = 0;

  @override
  Future<void> start() async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> poke() async {}
  @override
  Future<SharePermissions> permissions() async => granted;
  @override
  Future<bool> requestNotifications() async => granted.notifications;
  @override
  Future<SharePermissions> requestPermissions() async {
    requests++;
    return granted;
  }

  /// What Android answers when asked for the SOS tile or widget.
  SosShortcut shortcut = SosShortcut.added;
  final shortcuts = <String>[];

  @override
  Future<SosShortcut> addSosTile() async {
    shortcuts.add('tile');
    return shortcut;
  }

  @override
  Future<SosShortcut> addSosWidget() async {
    shortcuts.add('widget');
    return shortcut;
  }
}

/// Records what the share card asks for and keeps the store in step, so
/// the card redraws as it would on a phone.
class FakeShareActions extends ShareActions {
  FakeShareActions(super.ref);

  final calls = <String>[];
  InMemoryShareStore get _mem =>
      ref.read(shareStoreProvider) as InMemoryShareStore;

  Future<void> _set(ShareState state) async {
    await _mem.save(state);
    ref.read(shareRevisionProvider.notifier).bump();
  }

  ShareState get _now =>
      _mem.state ?? ShareState.fresh(ref.read(myUserIdProvider)!);

  @override
  Future<void> startSharing(String spaceId) async {
    calls.add('start $spaceId');
    await _set(
      _now.copyWith(
        circles: [
          CirclePackage(spaceId: spaceId, epoch: 1, boxPublic: Uint8List(32)),
        ],
      ),
    );
  }

  @override
  Future<void> stopSharing(String spaceId) async {
    calls.add('stop $spaceId');
    await _set(_now.copyWith(circles: const []));
  }

  @override
  Future<void> pause(Duration? duration) async {
    calls.add('pause ${duration?.inMinutes}');
    await _set(
      _now.copyWith(
        pausedUntil: () =>
            duration == null ? null : DateTime.now().add(duration),
        pausedOpenEnded: duration == null,
      ),
    );
  }

  @override
  Future<void> resume() async {
    calls.add('resume');
    await _set(_now.copyWith(pausedUntil: () => null, pausedOpenEnded: false));
  }

  @override
  Future<void> shareLive([Duration duration = const Duration(hours: 1)]) async {
    calls.add('live');
    await _set(_now.copyWith(liveUntil: () => DateTime.now().add(duration)));
  }

  @override
  Future<void> stopLive() async {
    calls.add('stop live');
    await _set(_now.copyWith(liveUntil: () => null));
  }

  @override
  Future<void> setApproximate(String spaceId, bool on) async {
    calls.add('approximate $spaceId $on');
    await _set(
      _now.copyWith(
        circles: [
          for (final c in _now.circles)
            c.spaceId == spaceId ? c.copyWith(approximate: on) : c,
        ],
      ),
    );
  }

  @override
  Future<TripShare?> startTrip({Duration? length, String? name}) async {
    calls.add('trip ${length?.inHours}');
    if (!_now.sharing) return null;
    final trip = TripShare.create(DateTime.now(), length: length, name: name);
    await _set(_now.copyWith(trip: () => trip));
    return trip;
  }

  @override
  Future<void> stopTrip() async {
    calls.add('stop trip');
    await _set(_now.copyWith(trip: () => null));
  }

  @override
  Future<void> refreshPackages() async {}

  /// What the safety buttons send; [online] false makes them fail.
  bool online = true;

  Future<bool> _sent(String what, [ShareState Function(ShareState)? f]) async {
    calls.add(what);
    if (!online) return false;
    if (f != null) await _set(f(_now));
    return true;
  }

  @override
  Future<bool> checkIn(String spaceId, {String? note}) =>
      _sent('checkin $spaceId ${note ?? ''}'.trim());

  @override
  Future<bool> askCheckIn(String spaceId, String userId) =>
      _sent('ask $spaceId $userId');

  @override
  Future<bool> startTimer(String spaceId, DateTime until) => _sent(
    'timer $spaceId',
    (s) => s.copyWith(
      timer: () => SafetyRun(spaceId: spaceId, until: until),
    ),
  );

  @override
  Future<bool> endTimer() =>
      _sent('timer end', (s) => s.copyWith(timer: () => null));

  @override
  Future<bool> startSos(String spaceId) => _sent(
    'sos $spaceId',
    (s) => s.copyWith(
      sos: () => SafetyRun(
        spaceId: spaceId,
        until: DateTime.now().add(const Duration(hours: 1)),
      ),
    ),
  );

  @override
  Future<bool> endSos() => _sent('sos end', (s) => s.copyWith(sos: () => null));

  @override
  Future<bool> cancelCrash() =>
      _sent('crash ok', (s) => s.copyWith(crash: () => null));

  @override
  Future<bool> crashSosNow() =>
      _sent('crash sos', (s) => s.copyWith(crash: () => null));
}

late FakeReminderActions reminderActions;

class FakeReminderActions extends ReminderActions {
  FakeReminderActions(super.ref);
  final calls = <String>[];

  @override
  Future<bool> create(
    String spaceId, {
    required String to,
    required String placeId,
    required bool onLeave,
    String? note,
  }) async {
    calls.add(
      'create $spaceId $to $placeId ${onLeave ? 'leave' : 'arrive'} $note',
    );
    return true;
  }

  @override
  Future<bool> cancel(String spaceId, OpenReminder reminder) async {
    calls.add('cancel $spaceId ${reminder.id}');
    return true;
  }

  @override
  Future<void> syncMine(String spaceId) async {}
}

Widget app(
  Widget home, {
  FamilyData family = const FamilyData(ready: true, loading: false),
  Locale locale = ZtLanguages.english,
  String me = mum,
  ShareState? share,
  Map<String, MemberLocation> locations = const {},
  FakeShareService? service,
  List<ZtPlace> places = const [],
  List<CircleEvent> events = const [],
  AlertState? alerts,
  bool plus = false,
  Map<DateTime, List<TimelineEntry>> history = const {},
  List<DriveSummary> drives = const [],
  List<OpenReminder> reminders = const [],
  FamilyHub hub = const FamilyHub(),
  PrivacyReading privacy = const NoPrivacyApp(),
  Map<String, MemberPrivacy> privacyShown = const {},
}) {
  alertStore = InMemoryAlertStore(alerts);
  locationServer = InMemoryLocationServer();
  shareService = service ?? FakeShareService();
  return ProviderScope(
    overrides: [
      ztAppConfigProvider.overrideWithValue(familyAppConfig),
      ztPreferencesStoreProvider.overrideWithValue(InMemoryPreferencesStore()),
      familyProvider.overrideWith((ref) async => family),
      myUserIdProvider.overrideWithValue(me),
      ztPendingJoinsProvider.overrideWith((ref) async => const []),
      ztSharingNameProvider.overrideWith(_MemoryName.new),
      familyActionsProvider.overrideWith((ref) => actions = FakeActions(ref)),
      shareStoreProvider.overrideWithValue(InMemoryShareStore(share)),
      locationBackendProvider.overrideWithValue(
        InMemoryLocationBackend(userId: me, server: locationServer),
      ),
      shareServiceProvider.overrideWithValue(shareService),
      shareActionsProvider.overrideWith(
        (ref) => shareActions = FakeShareActions(ref),
      ),
      circleLocationsProvider.overrideWith((ref, spaceId) async => locations),
      circlePlacesProvider.overrideWith((ref, spaceId) async => places),
      circleHubProvider.overrideWith((ref, spaceId) async => hub),
      privacyReaderProvider.overrideWithValue(FakePrivacyReader(privacy)),
      circlePrivacyProvider.overrideWith((ref, spaceId) async => privacyShown),
      privacyShareActionsProvider.overrideWith(
        (ref) => privacyActions = FakePrivacyShareActions(ref),
      ),
      circleEventsProvider.overrideWith((ref, spaceId) async => events),
      alertStoreProvider.overrideWithValue(alertStore),
      myDrivesProvider.overrideWith((ref) async => drives),
      circleRemindersProvider.overrideWith((ref, spaceId) async => reminders),
      reminderActionsProvider.overrideWith(
        (ref) => reminderActions = FakeReminderActions(ref),
      ),
      familyPlusProvider.overrideWithValue(plus),
      memberHistoryProvider.overrideWith(
        (ref, key) async => history[key.day] ?? const [],
      ),
      placeActionsProvider.overrideWith(
        (ref) => placeActions = FakePlaceActions(ref),
      ),
      alertActionsProvider.overrideWith(
        (ref) => alertActions = FakeAlertActions(ref),
      ),
      placeLocatorProvider.overrideWithValue(
        ZtPlaceRemindersFake(location: const ZtLatLng(32.0853, 34.7818)),
      ),
    ],
    child: MaterialApp(
      // The suite's real theme: its full-width buttons break rows that a
      // plain theme lets through.
      theme: ZtTheme.light(accent: familyAppConfig.accent),
      locale: locale,
      supportedLocales: ZtLanguages.supported,
      localizationsDelegates: const [
        AppL10n.delegate,
        ...ZtLanguages.delegates,
      ],
      // Made up front, so a test can ask what was done before anything was.
      builder: (context, child) => Consumer(
        builder: (context, ref, _) {
          ref.watch(familyActionsProvider);
          ref.watch(shareActionsProvider);
          ref.watch(placeActionsProvider);
          ref.watch(alertActionsProvider);
          ref.watch(reminderActionsProvider);
          ref.watch(privacyShareActionsProvider);
          return child!;
        },
      ),
      home: home,
    ),
  );
}

/// ZT Privacy on the phone, as a test wants it.
class FakePrivacyReader implements PrivacyReader {
  const FakePrivacyReader(this.reading);
  final PrivacyReading reading;

  @override
  Future<PrivacyReading> read() async => reading;
}

late FakePrivacyShareActions privacyActions;

/// Records turning the score on and off, and refreshes.
class FakePrivacyShareActions extends PrivacyShareActions {
  FakePrivacyShareActions(super.ref);

  final calls = <String>[];

  /// What [show] answers: false as if ZT Privacy had no score yet.
  bool showWorks = true;

  @override
  Future<bool> show(String spaceId) async {
    calls.add('show $spaceId');
    return showWorks;
  }

  @override
  Future<void> hide(String spaceId) async => calls.add('hide $spaceId');

  @override
  Future<void> refresh(
    String spaceId,
    MemberPrivacy shown,
    PrivacySummary now,
  ) async {
    if (PrivacyShareActions.needsRefresh(shown, now)) {
      calls.add('refresh $spaceId');
    }
  }
}
