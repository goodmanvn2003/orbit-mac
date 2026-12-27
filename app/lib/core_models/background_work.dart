import 'dart:io';

/// Whether bulk crypto, the database, and vault file IO stay off the UI
/// isolate.
///
/// On for Android and the Mac app. Host tests run inline on every platform,
/// because FakeAsync widget tests stall on isolate ports and real file IO.
final bool runsWorkInBackground = Platform.isAndroid ||
    (Platform.isMacOS && !Platform.environment.containsKey('FLUTTER_TEST'));
