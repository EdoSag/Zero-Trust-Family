// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppL10nEn extends AppL10n {
  AppL10nEn([String locale = 'en']) : super(locale);

  @override
  String get homeTitle => 'Family';

  @override
  String get settings => 'Settings';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get create => 'Create';

  @override
  String get remove => 'Remove';

  @override
  String get emptyTitle => 'Start your family circle';

  @override
  String get emptyBody =>
      'A circle is the group of people who share with each other. Create one and invite your family, or join a circle you were invited to. Everything in it is end-to-end encrypted: only the people in the circle can read it.';

  @override
  String get createCircle => 'Create a circle';

  @override
  String get joinCircle => 'Join with an invite';

  @override
  String get newCircleTitle => 'New circle';

  @override
  String get circleName => 'Circle name';

  @override
  String get circleNameHint => 'For example: Family';

  @override
  String get circleNameRequired => 'Enter a name';

  @override
  String get yourNameTitle => 'Your name in the circle';

  @override
  String get renameCircle => 'Rename circle';

  @override
  String get unnamedCircle => 'Family circle';

  @override
  String membersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get membersHeading => 'Members';

  @override
  String youSuffix(String name) {
    return '$name (you)';
  }

  @override
  String get owner => 'Owner';

  @override
  String get unnamedMember => 'No name';

  @override
  String get manageMembers => 'Members and invites';

  @override
  String get manageMembersHint =>
      'Invite, let people in, remove, or leave the circle';

  @override
  String get inviteSomeone => 'Invite someone';

  @override
  String get circleDescription =>
      'Only the people in this circle can read what is shared in it.';

  @override
  String get waitingTitle => 'Waiting to be let in';

  @override
  String get waitingBody =>
      'The circle\'s owner has to compare a code with you. Tap to see it.';

  @override
  String get stopWaiting => 'Stop waiting';

  @override
  String get couldNotCreate =>
      'Couldn\'t create the circle. Check your internet connection and try again.';

  @override
  String get couldNotSave =>
      'Couldn\'t save. Check your internet connection and try again.';

  @override
  String get couldNotLoad =>
      'Couldn\'t load your circles. Check your internet connection.';

  @override
  String get circleGone => 'You\'re no longer in this circle.';

  @override
  String get notifyChannelName => 'Location sharing';

  @override
  String get notifySharingTitle => 'Sharing your location';

  @override
  String get notifySharingBody =>
      'Your family circle can see where you are. Open ZT Family to pause.';

  @override
  String get notifyPausedTitle => 'Location sharing paused';

  @override
  String get notifyPausedBody =>
      'Your circle sees \"Paused\". Open ZT Family to resume.';

  @override
  String get notifyUnlockTitle => 'Open ZT Family to keep sharing';

  @override
  String get notifyUnlockBody =>
      'Someone joined or left your circle. Open the app once so your location reaches them again.';

  @override
  String get notSharing => 'Not sharing';

  @override
  String get pausedStatus => 'Paused';

  @override
  String pausedUntil(String time) {
    return 'Paused until $time';
  }

  @override
  String battery(int percent) {
    return 'Battery $percent%';
  }

  @override
  String batteryCharging(int percent) {
    return 'Charging $percent%';
  }

  @override
  String get justNow => 'Just now';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String get shareConsentTitle => 'Share your location';

  @override
  String get shareConsentBody =>
      'ZT Family collects your location to share it with the people in this circle, also when the app is closed or not in use. It is end-to-end encrypted: only the people in the circle can see it, not us and not the server.\n\nThe circle also sees where you have been, for as long as it keeps history (7 days unless its owner changes it). You can erase yours at any time.\n\nA notification shows while sharing is on. You can pause or stop at any time.';

  @override
  String get notNow => 'Not now';

  @override
  String get continueLabel => 'Continue';

  @override
  String get locationPermissionNeeded =>
      'ZT Family needs location access to share where you are.';

  @override
  String get circleKeyNotReady =>
      'This circle isn\'t ready on this phone yet. Try again in a moment.';

  @override
  String get pauseHour => 'For 1 hour';

  @override
  String get pauseTomorrow => 'Until tomorrow morning';

  @override
  String get pauseUntilResumed => 'Until I turn it back on';

  @override
  String get shareOffTitle => 'You\'re not sharing your location';

  @override
  String get shareOffBody =>
      'Turn on sharing so this circle can see where you are.';

  @override
  String get shareOnTitle => 'You\'re sharing your location';

  @override
  String get shareOnBody =>
      'Your circle sees where you are and your battery. It updates more often when you move.';

  @override
  String get sharePausedTitle => 'Sharing is paused';

  @override
  String get sharePausedOpenBody =>
      'Your circle sees \"Paused\" until you resume.';

  @override
  String sharePausedUntilBody(String time) {
    return 'Your circle sees \"Paused\" until $time.';
  }

  @override
  String get shareLiveTitle => 'Sharing live';

  @override
  String shareLiveBody(String time) {
    return 'Your circle sees you move every few seconds until $time.';
  }

  @override
  String get shareStale =>
      'Someone joined or left this circle. Sharing with it starts again now that the app is open.';

  @override
  String get needsAlwaysHint =>
      'For sharing to keep going after your phone restarts, allow location \"All the time\" for ZT Family.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get shareTurnOn => 'Share my location';

  @override
  String get shareTurnOff => 'Stop sharing';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get shareLiveHour => 'Share live for 1 hour';

  @override
  String get stopLive => 'Stop live';

  @override
  String get showOnMap => 'Show on map';

  @override
  String get notifyAlertsTitle => 'Family alerts are on';

  @override
  String get notifyAlertsBody =>
      'You\'ll be told when someone arrives at or leaves a place.';

  @override
  String alertArrived(String name, String place) {
    return '$name arrived at $place';
  }

  @override
  String alertLeft(String name, String place) {
    return '$name left $place';
  }

  @override
  String alertArrivedSomewhere(String name) {
    return '$name arrived at a saved place';
  }

  @override
  String alertLeftSomewhere(String name) {
    return '$name left a saved place';
  }

  @override
  String alertAt(String time) {
    return 'At $time';
  }

  @override
  String get alertsChannelName => 'Family alerts';

  @override
  String get alertsQuietChannelName => 'Family alerts during quiet hours';

  @override
  String get placesHeading => 'Places';

  @override
  String get placesEmpty =>
      'Add Home, School or Work to know when someone arrives or leaves.';

  @override
  String placeHere(String names) {
    return 'Here now: $names';
  }

  @override
  String get addPlace => 'Add a place';

  @override
  String get editPlace => 'Edit place';

  @override
  String get placeName => 'Name';

  @override
  String get placeNameHint => 'Home, School, Work';

  @override
  String get placeNameRequired => 'Enter a name';

  @override
  String get placeWhere => 'Where';

  @override
  String get placeNoPositionYet => 'No position yet';

  @override
  String get placeUseHere => 'Use where I am now';

  @override
  String get placePaste => 'Or paste coordinates or a map link';

  @override
  String get placeBadPaste => 'No position found in that text';

  @override
  String get placeNoLocation =>
      'Couldn\'t get your position. Check that location is on.';

  @override
  String get placeNeedsPosition => 'Choose where the place is';

  @override
  String get placeSize => 'Size';

  @override
  String meters(int count) {
    return '$count m';
  }

  @override
  String get placeSizeHint =>
      'Bigger places notice arrivals sooner but less exactly. Arrivals are worked out on each phone; the server never sees your places.';

  @override
  String get tooManyPlaces => 'This circle has as many places as it can keep.';

  @override
  String get removePlace => 'Remove place';

  @override
  String removePlaceTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get removePlaceBody =>
      'Nobody in the circle will get alerts for it any more.';

  @override
  String get recentHeading => 'Today';

  @override
  String get alertsTitle => 'Alerts on this phone';

  @override
  String get alertsBody =>
      'Get a notification when someone arrives at or leaves a place, also while ZT Family is locked. To read them, this phone keeps the circle\'s location key in its secure hardware.';

  @override
  String get alertsAbout => 'Alerts about';

  @override
  String get quietHours => 'Quiet hours';

  @override
  String get quietOff => 'Off';

  @override
  String quietOnSummary(String from, String to) {
    return '$from to $to, alerts without sound';
  }

  @override
  String quietRange(String from, String to) {
    return '$from to $to';
  }

  @override
  String get quietCustom => 'Choose times';

  @override
  String get quietFrom => 'Quiet from';

  @override
  String get quietTo => 'Quiet until';

  @override
  String eventCheckin(String name) {
    return '$name checked in';
  }

  @override
  String eventAsk(String name) {
    return '$name asks you to check in';
  }

  @override
  String eventTimer(String name, String time) {
    return '$name started a safety timer until $time';
  }

  @override
  String eventTimerEnd(String name) {
    return '$name is OK';
  }

  @override
  String eventOverdue(String name, String time) {
    return '$name didn\'t check in by $time';
  }

  @override
  String eventSos(String name) {
    return '$name sent an SOS';
  }

  @override
  String eventSosEnd(String name) {
    return '$name is safe now';
  }

  @override
  String get sosChannelName => 'SOS and missed check-ins';

  @override
  String timerReminderTitle(String time) {
    return 'Your safety timer ends at $time';
  }

  @override
  String get timerReminderBody => 'Tap I\'m OK, or your circle is alerted.';

  @override
  String get imOk => 'I\'m OK';

  @override
  String get imSafe => 'I\'m safe';

  @override
  String get send => 'Send';

  @override
  String get couldNotSend =>
      'Couldn\'t send. Check your connection and try again.';

  @override
  String get safetyTitle => 'Safety';

  @override
  String get safetyNeedsSharing =>
      'Share your location with this circle to use check-ins, the safety timer and SOS.';

  @override
  String get safetyBody =>
      'Check-ins and SOS go to everyone in this circle with your location.';

  @override
  String get checkinButton => 'I\'m here';

  @override
  String get checkinTitle => 'Check in';

  @override
  String get checkinNote => 'Note (optional)';

  @override
  String get checkinNoteHint => 'Got to practice';

  @override
  String get checkinSent => 'Checked in';

  @override
  String get askButton => 'Ask someone to check in';

  @override
  String get askWho => 'Who should check in?';

  @override
  String askSent(String name) {
    return 'Asked $name to check in';
  }

  @override
  String get timerButton => 'Safety timer';

  @override
  String get timerQuestion => 'Alert my circle if I don\'t check in';

  @override
  String get timerPick => 'By a time I choose';

  @override
  String timerStarted(String time) {
    return 'Timer set until $time';
  }

  @override
  String timerActive(String time) {
    return 'Safety timer until $time. If you don\'t tap I\'m OK by then, your circle is alerted and sees you live.';
  }

  @override
  String get timerEnded => 'Timer ended';

  @override
  String get sosButton => 'Hold for SOS';

  @override
  String get sosHoldHint => 'Hold the button for 2 seconds to send an SOS';

  @override
  String get sosSent => 'SOS sent. Your circle sees you live for an hour.';

  @override
  String get sosActive => 'SOS sent. Your circle sees where you are, live.';

  @override
  String get sosEnded => 'Your circle knows you\'re safe';

  @override
  String timerInMinutes(int minutes) {
    return 'In $minutes minutes';
  }

  @override
  String timerInHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'In $hours hours',
      one: 'In 1 hour',
    );
    return '$_temp0';
  }

  @override
  String eventPoint(String name) {
    return '$name was here';
  }

  @override
  String get historyHeading => 'History';

  @override
  String historyOf(String name) {
    return '$name: history';
  }

  @override
  String get historyOpen => 'History';

  @override
  String get historyEmpty =>
      'Nothing for this day. History shows only while sharing is on.';

  @override
  String get historyToday => 'Today';

  @override
  String get historyYesterday => 'Yesterday';

  @override
  String historyAt(String place) {
    return 'At $place';
  }

  @override
  String get historyStayed => 'Stayed in one spot';

  @override
  String historySince(String time) {
    return 'Since $time';
  }

  @override
  String historyRange(String from, String to, String length) {
    return '$from to $to, $length';
  }

  @override
  String historyMoved(String distance, String length) {
    return 'On the move: $distance, $length';
  }

  @override
  String kilometers(String km) {
    return '$km km';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHours(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get historyDaysTitle => 'Keep history for';

  @override
  String historyDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get historyKeptBody =>
      'Places people were, check-ins and alerts, end-to-end encrypted. The server deletes them after this many days.';

  @override
  String get historyOwnerOnly => 'Only the circle\'s owner can change this.';

  @override
  String get plusBadge => 'Plus';

  @override
  String get historyNeedsPlus =>
      'Keeping history for more than 7 days is part of Plus. Safety (the map, check-ins, the safety timer and SOS) is always free.';

  @override
  String placesNeedPlus(int count) {
    return 'More than $count places is part of Plus. Safety (the map, check-ins, the safety timer and SOS) is always free.';
  }

  @override
  String get seePlans => 'See plans';

  @override
  String get eraseMyHistory => 'Erase my history in this circle';

  @override
  String get eraseMyHistoryBody =>
      'Deletes every position, check-in and alert you sent to this circle. Your current location stays shared while sharing is on.';

  @override
  String get erase => 'Erase';

  @override
  String get historyErased => 'Your history in this circle was erased';

  @override
  String get historyCouldNotLoad =>
      'Couldn\'t load the history. Check your internet connection.';

  @override
  String eventCrash(String name) {
    return '$name may have been in a car crash';
  }

  @override
  String eventDrive(String name, String km, String kmh) {
    return '$name drove $km km (top speed $kmh km/h)';
  }

  @override
  String get crashCountdownTitle => 'Were you in a crash?';

  @override
  String crashCountdownBody(String time) {
    return 'Your circles get an SOS with your location at $time, unless you tap I\'m OK.';
  }

  @override
  String get crashSendNow => 'Send SOS now';

  @override
  String get crashSosSentTitle => 'SOS sent to your circles';

  @override
  String get crashSosSentBody =>
      'They see your live location for an hour. Tap I\'m safe when you are.';

  @override
  String get drivingTitle => 'Driving';

  @override
  String get drivingSubtitle => 'Drive summaries and crash detection';

  @override
  String get drivingNeedsSharing =>
      'Turn on location sharing with this circle to use these.';

  @override
  String get drivesSwitch => 'Drive summaries';

  @override
  String get drivesSwitchBody =>
      'Keeps a summary of each drive on this phone: distance, speed, hard braking and phone use. Uses satellites every second while you drive.';

  @override
  String get shareDrivesSwitch => 'Share my drives with this circle';

  @override
  String get shareDrivesBody =>
      'The circle sees each drive\'s summary in your history, end-to-end encrypted.';

  @override
  String get shareDrivesNeedsPlus =>
      'Sharing drive summaries with a circle is part of Plus. Your own drive summaries and crash detection stay free.';

  @override
  String get crashSwitch => 'Crash detection';

  @override
  String get crashSwitchBody =>
      'If the phone feels a hard crash while driving and then stops, it rings for 60 seconds, then sends an SOS with your location to all your circles.';

  @override
  String get crashDisclaimer =>
      'Crash detection can miss a crash or ring when there was none. It does not call emergency services: in an emergency, call your local emergency number.';

  @override
  String get turnOn => 'Turn on';

  @override
  String get myDrivesHeading => 'My drives (on this phone)';

  @override
  String get noDrivesYet =>
      'No drives yet. They show here after you drive with drive summaries on.';

  @override
  String driveSpeeds(String top, String average) {
    return 'Top $top km/h · average $average km/h';
  }

  @override
  String hardBrakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hard brakes',
      one: '1 hard brake',
    );
    return '$_temp0';
  }

  @override
  String rapidStarts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rapid starts',
      one: '1 rapid start',
    );
    return '$_temp0';
  }

  @override
  String phoneUseMinutes(int minutes) {
    return 'Phone used $minutes min';
  }

  @override
  String get eraseMyDrives => 'Erase my drives';

  @override
  String get eraseMyDrivesBody =>
      'Deletes the drives kept on this phone. Drives already shared stay in the circle\'s history until it deletes them.';

  @override
  String get drivesErased => 'Drives erased';

  @override
  String get approximateStatus => 'Approximate';

  @override
  String get approximateSwitch => 'Approximate location';

  @override
  String get approximateBody =>
      'This circle sees only the area you\'re in (about 3 km across), not the exact spot. An SOS always sends your exact location.';

  @override
  String eventRemind(String name) {
    return '$name set a place reminder';
  }

  @override
  String eventRemindDone(String name, String place) {
    return '$name got a reminder at $place';
  }

  @override
  String eventRemindDoneSomewhere(String name) {
    return '$name got a place reminder';
  }

  @override
  String eventRemindCancel(String name) {
    return '$name took back a place reminder';
  }

  @override
  String reminderFrom(String name) {
    return 'Reminder from $name';
  }

  @override
  String reminderArriving(String place) {
    return 'when arriving at $place';
  }

  @override
  String reminderLeaving(String place) {
    return 'when leaving $place';
  }

  @override
  String get remindersTitle => 'Place reminders';

  @override
  String get remindersSubtitle => 'Remind someone when they get somewhere';

  @override
  String get remindersBody =>
      'A reminder goes off on that person\'s own phone when they arrive at or leave one of the circle\'s places, and you\'re told when it does. Like everything here, it\'s end-to-end encrypted.';

  @override
  String get remindersEmpty => 'No reminders waiting';

  @override
  String get reminderNew => 'New reminder';

  @override
  String get reminderWho => 'For';

  @override
  String get reminderWhere => 'Place';

  @override
  String get reminderOnArrive => 'Arriving';

  @override
  String get reminderOnLeave => 'Leaving';

  @override
  String get reminderWhat => 'Reminder';

  @override
  String get reminderWhatHint => 'Call me when you get there';

  @override
  String get reminderNoNote => 'Reminder';

  @override
  String reminderFor(String who, String when, String from) {
    return 'For $who, $when · from $from';
  }

  @override
  String get reminderCancel => 'Take back';

  @override
  String get reminderSent => 'Reminder set';

  @override
  String get reminderNotSent =>
      'Couldn\'t set the reminder. Location sharing must be on in this circle, and you need a connection.';

  @override
  String get reminderNeedsPlace => 'Add a place to the circle first.';

  @override
  String get unknownPlace => 'a place';

  @override
  String get tripTitle => 'Share my trip';

  @override
  String get tripSubtitle => 'A link anyone can open, for an hour or so';

  @override
  String get tripBody =>
      'Anyone you send the link to sees where you are on a web page until it ends. They don\'t need the app or an account. The key is part of the link, so our server can\'t see your location.';

  @override
  String get tripLength => 'For how long';

  @override
  String get tripOneHour => '1 hour';

  @override
  String get tripTwoHours => '2 hours';

  @override
  String get tripFourHours => '4 hours';

  @override
  String get tripStart => 'Start sharing';

  @override
  String tripActive(String time) {
    return 'Your trip is shared until $time';
  }

  @override
  String get tripActiveBody =>
      'Anyone with this link sees where you are. Stop sharing at any time; the link then stops working.';

  @override
  String get tripSend => 'Send link';

  @override
  String get tripCopy => 'Copy link';

  @override
  String get tripCopied => 'Link copied';

  @override
  String get tripStop => 'Stop sharing';

  @override
  String get tripStopped => 'Your trip isn\'t shared any more';

  @override
  String get tripNeedsSharing =>
      'Turn on location sharing with a circle first: the trip link uses the same updates.';

  @override
  String tripShareText(String time, String link) {
    return 'Follow my trip until $time: $link';
  }

  @override
  String get tripPausedNote =>
      'Sharing is paused, so the link shows \"Paused\" until you resume.';

  @override
  String tripOn(String time) {
    return 'Trip link on until $time';
  }

  @override
  String get hubTitle => 'Family hub';

  @override
  String get hubSubtitle =>
      'Calendar, lists and medicines shared with this circle';

  @override
  String get hubComingUp => 'Coming up';

  @override
  String get hubLists => 'Lists';

  @override
  String get hubMedsToday => 'Medicines today';

  @override
  String get hubOther => 'From other apps';

  @override
  String get hubOtherTasks => 'Other tasks';

  @override
  String get hubUnnamedList => 'List';

  @override
  String get hubAllDone => 'All done';

  @override
  String hubDoneCount(int count) {
    return '$count done';
  }

  @override
  String get hubTaken => 'Taken';

  @override
  String hubDue(String when) {
    return 'Due $when';
  }

  @override
  String get hubEmptyTitle => 'Nothing shared with this circle yet';

  @override
  String get hubEmptyBody =>
      'When your family shares calendar events in ZT Calendar, lists in ZT Tasks, medicines in ZT Meds or documents in ZT Wallet with this circle, they show up here together.';

  @override
  String get hubReadOnly => 'To change something, open the app it comes from.';

  @override
  String get hubToday => 'Today';

  @override
  String get hubTomorrow => 'Tomorrow';

  @override
  String get hubDocuments => 'Family documents';

  @override
  String hubExpires(String date) {
    return 'Expires $date';
  }

  @override
  String hubExpired(String date) {
    return 'Expired $date';
  }

  @override
  String get hubInWallet => 'Details in ZT Wallet';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyIntro =>
      'ZT Privacy\'s score and how many things it points out, for members who choose to show them here. Never which things or which apps.';

  @override
  String get privacyShowMine => 'Show my privacy score here';

  @override
  String get privacyShowMineHint =>
      'From ZT Privacy on this phone, updated when this circle is opened.';

  @override
  String privacyMemberLine(int score, int open, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      open,
      locale: localeName,
      other: '$open things to look at',
      one: '1 thing to look at',
      zero: 'nothing to fix',
    );
    return 'Score $score · $_temp0 · $date';
  }

  @override
  String get privacyNoScore => 'Open ZT Privacy once first.';

  @override
  String get needsAccountTitle => 'ZT Family needs an account';

  @override
  String get needsAccountBody =>
      'Your circle shares places, check-ins and alerts with each other, and that goes through your ZT account. It stays end-to-end encrypted: we can\'t see where anyone is.';

  @override
  String get needsAccountOthers => 'The other ZT apps work without an account.';

  @override
  String get needsAccountContinue => 'Sign in or create an account';

  @override
  String eventLowBattery(String name, int percent) {
    return '$name\'s battery is low ($percent%)';
  }

  @override
  String eventLowBatteryUnknown(String name) {
    return '$name\'s battery is low';
  }

  @override
  String eventPhoneOff(String name) {
    return '$name\'s phone is turning off';
  }

  @override
  String get lowBatterySwitch => 'Low battery alert';

  @override
  String lowBatteryBody(int percent) {
    return 'When your battery drops to $percent% or your phone turns off, your circles are told and see where you were.';
  }

  @override
  String get sosWaitingTitle => 'SOS not sent yet';

  @override
  String get sosWaitingBody =>
      'No connection. ZT Family keeps trying for an hour.';

  @override
  String get sosCancel => 'Cancel SOS';

  @override
  String get sosShortcuts => 'SOS without opening the app';

  @override
  String get sosShortcutsBody =>
      'Add an SOS button to your quick settings or your home screen. It counts down 5 seconds, then sends an SOS with your location to all your circles, even while the phone is locked.';

  @override
  String get sosAddTile => 'Add quick settings tile';

  @override
  String get sosAddWidget => 'Add home screen widget';

  @override
  String get sosTileAdded => 'The SOS tile is in your quick settings';

  @override
  String get sosTileByHand =>
      'Open quick settings, tap the pencil, and drag “ZT Family SOS” in';

  @override
  String get sosWidgetByHand =>
      'Long-press your home screen, pick Widgets, then ZT Family';

  @override
  String get close => 'Close';
}
