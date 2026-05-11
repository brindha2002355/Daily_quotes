// // services/notification_service.dart
// import 'dart:ui';
// import 'package:awesome_notifications/awesome_notifications.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import '../models/notification_state.dart';
// import '../view/widgets/app_navigator.dart';
// import 'content_repository.dart';
//
// class NotificationService {
//   static const _boxName = 'notif_state';
//
//   static const _defaultPattern = [
//     'quote', 'quote', 'quote', 'quote',
//     'verse_en',
//     'quote', 'quote', 'quote', 'quote',
//     'verse_ta',
//   ];
//
//   // ── INIT ────────────────────────────────────────────────────────
//   static Future<void> init() async {
//     if (!Hive.isAdapterRegistered(3)) {
//       Hive.registerAdapter(NotificationStateAdapter());
//     }
//     if (!Hive.isBoxOpen(_boxName)) {
//       await Hive.openBox<NotificationState>(_boxName);
//     }
//
//     await AwesomeNotifications().initialize(
//       null,
//       [
//         NotificationChannel(
//           channelKey: 'daily_blessings',
//           channelName: 'Daily Blessings',
//           channelDescription: 'Your daily spiritual content',
//           importance: NotificationImportance.High,
//           defaultColor: const Color(0xFFD4AF37),
//           playSound: true,
//           enableVibration: true,
//         ),
//       ],
//       debug: false,
//     );
//
//     final allowed = await AwesomeNotifications().isNotificationAllowed();
//     if (!allowed) {
//       await AwesomeNotifications().requestPermissionToSendNotifications();
//     }
//   }
//
//   // ── LISTENER SETUP ──────────────────────────────────────────────
//   // ✅ Only action listener needed — no _onNotificationDisplayed
//   //    because we pre-schedule 30 days upfront
//   static Future<void> startListening() async {
//     await AwesomeNotifications().setListeners(
//       onActionReceivedMethod: _onActionReceived,
//     );
//   }
//
//   @pragma('vm:entry-point')
//   static Future<void> _onActionReceived(ReceivedAction action) async {
//     final payload = action.payload ?? {};
//     AppNavigator.goToContent(
//       type: payload['type'] ?? '',
//       index: int.tryParse(payload['index'] ?? '0') ?? 0,
//     );
//   }
//
//   // ── GET STATE ───────────────────────────────────────────────────
//   static NotificationState _getState(String userId) {
//     final box = Hive.box<NotificationState>(_boxName);
//     final existing = box.get(userId);
//     if (existing != null) return existing;
//
//     final hash = userId.hashCode.abs();
//     final state = NotificationState(
//       quoteIndex:   hash % ContentRepository.quoteCount,
//       verseEnIndex: hash % ContentRepository.verseEnCount,
//       verseTaIndex: hash % ContentRepository.verseTaCount,
//       patternStep:  0,
//       notifEnabled: true,
//       contentType:  'verse_en', // ✅ default: English verse, not quotes
//     );
//     box.put(userId, state);
//     return state;
//   }
//
//   static Future<void> _saveState(String userId, NotificationState state) async {
//     final box = Hive.box<NotificationState>(_boxName);
//     await box.put(userId, state);
//   }
//
//   // ── SCHEDULE 30 DAYS ────────────────────────────────────────────
//   static Future<void> scheduleForUser(String userId) async {
//     final state = _getState(userId);
//     if (!state.notifEnabled) return;
//
//     // ✅ Already scheduled today? Skip — don't overwrite lastType/lastIndex
//     final today = DateTime.now();
//     final todayStr = '${today.year}-${today.month}-${today.day}';
//     if (state.lastScheduledDate == todayStr) {
//       print('✅ Already scheduled today — skipping');
//       return;
//     }
//
//     await cancelForUser(userId);
//     await _scheduleUpcoming(userId, state, days: 30);
//   }
//
//   // ── CANCEL ALL 30 SLOTS ─────────────────────────────────────────
//   static Future<void> cancelForUser(String userId) async {
//     final baseId = userId.hashCode.abs() % 2000000000;
//     for (int i = 0; i < 30; i++) {
//       await AwesomeNotifications().cancel(baseId + i);
//     }
//   }
//
//   // ── UPDATE SETTINGS (called from SettingsPage) ──────────────────
//   static Future<void> updateSettings({
//     required String userId,
//     required bool enabled,
//     required String contentType,
//   }) async {
//     final state = _getState(userId);
//     state.notifEnabled = enabled;
//     state.contentType  = contentType;
//     state.patternStep  = 0;
//     state.lastScheduledDate = null; // ✅ force re-schedule on next open
//     await _saveState(userId, state);
//
//     await cancelForUser(userId);
//     if (enabled) await _scheduleUpcoming(userId, state, days: 30);
//   }
//
//   // ── CORE: PRE-SCHEDULE 30 DAYS ──────────────────────────────────
//   static Future<void> _scheduleUpcoming(
//       String userId, NotificationState state, {required int days}) async {
//
//     final baseId = userId.hashCode.abs() % 2000000000;
//     final now = DateTime.now();
//
//     DateTime startTime = DateTime(now.year, now.month, now.day, 6, 0, 0);
//     if (!now.isBefore(startTime)) {
//       startTime = startTime.add(const Duration(days: 1));
//     }
//
//     int quoteIdx    = state.quoteIndex;
//     int verseEnIdx  = state.verseEnIndex;
//     int verseTaIdx  = state.verseTaIndex;
//     int patternStep = state.patternStep;
//
//     for (int i = 0; i < days; i++) {
//       final day  = startTime.add(Duration(days: i));
//       final type = _pickTypeFromStep(state.contentType, patternStep);
//       final content = _buildContentFromIndexes(
//           type, quoteIdx, verseEnIdx, verseTaIdx);
//
//       // ✅ Save day-1 content so HomeScreen shows it immediately
//       if (i == 0) {
//         state.lastType  = type;
//         state.lastIndex = int.parse(content['index']!);
//       }
//
//       await AwesomeNotifications().createNotification(
//         content: NotificationContent(
//           id: baseId + i,
//           channelKey: 'daily_blessings',
//           title: content['title']!,
//           body: content['preview']!,
//           notificationLayout: NotificationLayout.BigText,
//           payload: {
//             'type': type,
//             'index': content['index']!,
//             'userId': userId,
//           },
//         ),
//         schedule: NotificationCalendar(
//           year: day.year,
//           month: day.month,
//           day: day.day,
//           hour: 6,
//           minute: 0,
//           second: 0,
//           repeats: false,
//           allowWhileIdle: true,
//           preciseAlarm: true,
//         ),
//       );
//
//       switch (type) {
//         case 'quote':
//           quoteIdx = (quoteIdx + 1) % ContentRepository.quoteCount;
//           break;
//         case 'verse_en':
//           verseEnIdx = (verseEnIdx + 1) % ContentRepository.verseEnCount;
//           break;
//         case 'verse_ta':
//           verseTaIdx = (verseTaIdx + 1) % ContentRepository.verseTaCount;
//           break;
//       }
//       patternStep = (patternStep + 1) % _defaultPattern.length;
//     }
//
//
//     state.lastScheduledDate = '${now.year}-${now.month}-${now.day}';
//     state.quoteIndex   = quoteIdx;
//     state.verseEnIndex = verseEnIdx;
//     state.verseTaIndex = verseTaIdx;
//     state.patternStep  = patternStep;
//     await _saveState(userId, state);
//
//     print('✅ Scheduled $days daily 6 AM notifications');
//   }
//   // ── PICK TYPE ───────────────────────────────────────────────────
//   static String _pickTypeFromStep(String contentType, int patternStep) {
//     if (contentType == 'quotes')   return 'quote';
//     if (contentType == 'verse_en') return 'verse_en';
//     if (contentType == 'verse_ta') return 'verse_ta';
//     // 'all' → follow pattern
//     return _defaultPattern[patternStep % _defaultPattern.length];
//   }
//
//   // ── BUILD CONTENT ───────────────────────────────────────────────
//   static Map<String, String> _buildContentFromIndexes(
//       String type, int quoteIdx, int verseEnIdx, int verseTaIdx) {
//     switch (type) {
//       case 'quote':
//         final q = ContentRepository.getQuote(quoteIdx);
//         return {
//           'title': '✨ Daily Meditation',
//           'preview': q['preview'] as String,
//           'index': '$quoteIdx',
//         };
//       case 'verse_en':
//         final v = ContentRepository.getVerseEn(verseEnIdx);
//         return {
//           'title': '📖 ${ContentRepository.formatVerseEnRef(v)}',
//           'preview': v['preview'] as String,
//           'index': '$verseEnIdx',
//         };
//       case 'verse_ta':
//         final v = ContentRepository.getVerseTa(verseTaIdx);
//         return {
//           'title': '📖 ${ContentRepository.formatVerseTaRef(v)}',
//           'preview': v['preview'] as String,
//           'index': '$verseTaIdx',
//         };
//       default:
//         return {
//           'title': '✨ Daily Blessing',
//           'preview': "Today's message",
//           'index': '0',
//         };
//     }
//   }
//
//
//   static Map<String, String> getContentForDisplay(String type, int index) {
//     switch (type) {
//       case 'quote':
//         final q = ContentRepository.getQuote(index);
//         return {
//           'title': '✨ Daily Quote',
//           'reference': '',              // ← nothing shown on card
//           'section': q['section'] ?? '',
//           'full': q['text'] as String,
//         };
//       case 'verse_en':
//         final v = ContentRepository.getVerseEn(index);
//         return {
//           'title': '📖 ${ContentRepository.formatVerseEnRef(v)}',
//           'reference': v['book'] as String,   // ← "Joshua", "John" etc.
//           'section': '',
//           'full': v['text'] as String,
//         };
//       case 'verse_ta':
//         final v = ContentRepository.getVerseTa(index);
//         return {
//           'title': '📖 ${ContentRepository.formatVerseTaRef(v)}',
//           'reference': v['book'] as String,   // ← Tamil book name
//           'section': '',
//           'full': v['text'] as String,
//         };
//       default:
//         return {'title': '', 'reference': '', 'section': '', 'full': ''};
//     }
//   }
//
//   // ── HOMESCREEN STATE HELPERS ────────────────────────────────────
//   static NotificationState? getCurrentState(String userId) {
//     try {
//       final box = Hive.box<NotificationState>(_boxName);
//       return box.get(userId);
//     } catch (_) {
//       return null;
//     }
//   }
//
//   // ✅ Fixed: was calling _pickType which no longer exists
//   static String getCurrentType(NotificationState state) =>
//       _pickTypeFromStep(state.contentType, state.patternStep);
//
//   static int getCurrentIndex(NotificationState state, String type) {
//     switch (type) {
//       case 'quote':    return state.quoteIndex;
//       case 'verse_en': return state.verseEnIndex;
//       case 'verse_ta': return state.verseTaIndex;
//       default:         return 0;
//     }
//   }
// }



// services/notification_service.dart
import 'dart:ui';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/notification_state.dart';
import '../view/widgets/app_navigator.dart';
import 'content_repository.dart';

class NotificationService {
  static const _boxName = 'notif_state';

  static const _defaultPattern = [
    'quote', 'quote', 'quote', 'quote',
    'verse_en',
    'quote', 'quote', 'quote', 'quote',
    'verse_ta',
  ];

  // ── INIT ────────────────────────────────────────────────────────
  static Future<void> init() async {
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(NotificationStateAdapter());
    }
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox<NotificationState>(_boxName);
    }

    await AwesomeNotifications().initialize(
      null,
      [
        NotificationChannel(
          channelKey: 'daily_blessings',
          channelName: 'Daily Blessings',
          channelDescription: 'Your daily spiritual content',
          importance: NotificationImportance.High,
          defaultColor: const Color(0xFFD4AF37),
          playSound: true,
          enableVibration: true,
        ),
      ],
      debug: false,
    );

    final allowed = await AwesomeNotifications().isNotificationAllowed();
    if (!allowed) {
      await AwesomeNotifications().requestPermissionToSendNotifications();
    }
  }

  // ── LISTENER SETUP ──────────────────────────────────────────────
  static Future<void> startListening() async {
    await AwesomeNotifications().setListeners(
      onActionReceivedMethod: _onActionReceived,
    );
  }

  @pragma('vm:entry-point')
  static Future<void> _onActionReceived(ReceivedAction action) async {
    final payload = action.payload ?? {};
    AppNavigator.goToContent(
      type: payload['type'] ?? '',
      index: int.tryParse(payload['index'] ?? '0') ?? 0,
    );
  }

  // ── GET STATE ───────────────────────────────────────────────────
  static NotificationState _getState(String userId) {
    final box = Hive.box<NotificationState>(_boxName);
    final existing = box.get(userId);
    if (existing != null) return existing;

    final hash = userId.hashCode.abs();
    final state = NotificationState(
      quoteIndex:   hash % ContentRepository.quoteCount,
      verseEnIndex: hash % ContentRepository.verseEnCount,
      verseTaIndex: hash % ContentRepository.verseTaCount,
      patternStep:  0,
      notifEnabled: true,
      contentType:  'quotes',  // ✅ இங்க மாத்தினா போதும் — verse_en → quotes
    );
    box.put(userId, state);
    return state;
  }

  static Future<void> _saveState(String userId, NotificationState state) async {
    final box = Hive.box<NotificationState>(_boxName);
    await box.put(userId, state);
  }

  // ── GET TODAY CONTENT ───────────────────────────────────────────
  // ✅ Same content all day — changes only next day at 6AM
  static Map<String, String> getTodayContent(String userId) {
    final state = _getState(userId);
    final now = DateTime.now();
    final todayStr = '${now.year}-${now.month}-${now.day}';

    // ✅ Same day — return already stored today's content
    if (state.todayDate == todayStr &&
        state.todayType?.isNotEmpty == true) {
      print('✅ Same day — returning stored content: ${state.todayType} #${state.todayIndex}');
      return getContentForDisplay(state.todayType!, state.todayIndex ?? 0);
    }

    // ✅ New day — pick content based on contentType and save it
    final type = _pickTypeFromStep(state.contentType, state.patternStep);
    int index;
    switch (type) {
      case 'quote':
        index = state.quoteIndex;
        break;
      case 'verse_en':
        index = state.verseEnIndex;
        break;
      case 'verse_ta':
        index = state.verseTaIndex;
        break;
      default:
        index = 0;
    }

    // Save today's content to Hive
    state.todayType  = type;
    state.todayIndex = index;
    state.todayDate  = todayStr;
    Hive.box<NotificationState>(_boxName).put(userId, state);

    print('✅ New day content saved: $type #$index for $todayStr');
    return getContentForDisplay(type, index);
  }

  // ── SCHEDULE 30 DAYS ────────────────────────────────────────────
  static Future<void> scheduleForUser(String userId) async {
    final state = _getState(userId);
    if (!state.notifEnabled) return;

    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month}-${today.day}';
    if (state.lastScheduledDate == todayStr) {
      print('✅ Already scheduled today — skipping');
      return;
    }

    await cancelForUser(userId);
    await _scheduleUpcoming(userId, state, days: 30);
  }

  // ── CANCEL ALL 30 SLOTS ─────────────────────────────────────────
  static Future<void> cancelForUser(String userId) async {
    final baseId = userId.hashCode.abs() % 2000000000;
    for (int i = 0; i < 30; i++) {
      await AwesomeNotifications().cancel(baseId + i);
    }
  }

  // ── UPDATE SETTINGS ─────────────────────────────────────────────
  // ✅ Does NOT change today's content — takes effect next day
  static Future<void> updateSettings({
    required String userId,
    required bool enabled,
    required String contentType,
  }) async {
    final state = _getState(userId);
    state.notifEnabled      = enabled;
    state.contentType       = contentType;
    state.patternStep       = 0;
    state.lastScheduledDate = null; // force reschedule

    // ✅ Do NOT touch todayType / todayIndex / todayDate
    // Today's homepage stays same — new type shows tomorrow
    await _saveState(userId, state);

    await cancelForUser(userId);
    if (enabled) await _scheduleUpcoming(userId, state, days: 30);
  }

  // ── CORE: PRE-SCHEDULE 30 DAYS ──────────────────────────────────
  static Future<void> _scheduleUpcoming(
      String userId, NotificationState state, {required int days}) async {

    final baseId = userId.hashCode.abs() % 2000000000;
    final now = DateTime.now();

    // Start from tomorrow 6AM if already past today's 6AM
    DateTime startTime = DateTime(now.year, now.month, now.day, 6, 0, 0);
    if (!now.isBefore(startTime)) {
      startTime = startTime.add(const Duration(days: 1));
    }

    int quoteIdx    = state.quoteIndex;
    int verseEnIdx  = state.verseEnIndex;
    int verseTaIdx  = state.verseTaIndex;
    int patternStep = state.patternStep;

    for (int i = 0; i < days; i++) {
      final day     = startTime.add(Duration(days: i));
      final type    = _pickTypeFromStep(state.contentType, patternStep);
      final content = _buildContentFromIndexes(
          type, quoteIdx, verseEnIdx, verseTaIdx);

      // ✅ Day 1 notification content — save as tomorrow's todayContent
      // (will be loaded when user opens app next day)
      if (i == 0) {
        state.lastType  = type;
        state.lastIndex = int.parse(content['index']!);
      }

      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: baseId + i,
          channelKey: 'daily_blessings',
          title: content['title']!,
          body: content['preview']!,
          notificationLayout: NotificationLayout.BigText,
          payload: {
            'type': type,
            'index': content['index']!,
            'userId': userId,
          },
        ),
        schedule: NotificationCalendar(
          year: day.year,
          month: day.month,
          day: day.day,
          hour: 6,
          minute: 0,
          second: 0,
          repeats: false,
          allowWhileIdle: true,
          preciseAlarm: true,
        ),
      );

      switch (type) {
        case 'quote':
          quoteIdx = (quoteIdx + 1) % ContentRepository.quoteCount;
          break;
        case 'verse_en':
          verseEnIdx = (verseEnIdx + 1) % ContentRepository.verseEnCount;
          break;
        case 'verse_ta':
          verseTaIdx = (verseTaIdx + 1) % ContentRepository.verseTaCount;
          break;
      }
      patternStep = (patternStep + 1) % _defaultPattern.length;
    }

    state.lastScheduledDate = '${now.year}-${now.month}-${now.day}';
    state.quoteIndex        = quoteIdx;
    state.verseEnIndex      = verseEnIdx;
    state.verseTaIndex      = verseTaIdx;
    state.patternStep       = patternStep;
    await _saveState(userId, state);

    print('✅ Scheduled $days daily 6AM notifications');
  }

  // ── PICK TYPE ───────────────────────────────────────────────────
  static String _pickTypeFromStep(String contentType, int patternStep) {
    if (contentType == 'quotes')   return 'quote';
    if (contentType == 'verse_en') return 'verse_en';
    if (contentType == 'verse_ta') return 'verse_ta';
    return _defaultPattern[patternStep % _defaultPattern.length];
  }

  // ── BUILD CONTENT ───────────────────────────────────────────────
  static Map<String, String> _buildContentFromIndexes(
      String type, int quoteIdx, int verseEnIdx, int verseTaIdx) {
    switch (type) {
      case 'quote':
        final q = ContentRepository.getQuote(quoteIdx);
        return {
          'title': '✨ Daily Meditation',
          'preview': q['preview'] as String,
          'index': '$quoteIdx',
        };
      case 'verse_en':
        final v = ContentRepository.getVerseEn(verseEnIdx);
        return {
          'title': '📖 ${ContentRepository.formatVerseEnRef(v)}',
          'preview': v['preview'] as String,
          'index': '$verseEnIdx',
        };
      case 'verse_ta':
        final v = ContentRepository.getVerseTa(verseTaIdx);
        return {
          'title': '📖 ${ContentRepository.formatVerseTaRef(v)}',
          'preview': v['preview'] as String,
          'index': '$verseTaIdx',
        };
      default:
        return {
          'title': '✨ Daily Blessing',
          'preview': "Today's message",
          'index': '0',
        };
    }
  }

  // ── GET CONTENT FOR DISPLAY ─────────────────────────────────────
  static Map<String, String> getContentForDisplay(String type, int index) {
    switch (type) {
      case 'quote':
        final q = ContentRepository.getQuote(index);
        return {
          'title': '✨ Daily Quote',
          'reference': '',
          'section': q['section'] ?? '',
          'full': q['text'] as String,
        };
      case 'verse_en':
        final v = ContentRepository.getVerseEn(index);
        return {
          'title': '📖 ${ContentRepository.formatVerseEnRef(v)}',
          'reference': v['book'] as String,
          'section': '',
          'full': v['text'] as String,
        };
      case 'verse_ta':
        final v = ContentRepository.getVerseTa(index);
        return {
          'title': '📖 ${ContentRepository.formatVerseTaRef(v)}',
          'reference': v['book'] as String,
          'section': '',
          'full': v['text'] as String,
        };
      default:
        return {'title': '', 'reference': '', 'section': '', 'full': ''};
    }
  }

  // ── HOMESCREEN HELPERS ──────────────────────────────────────────
  static NotificationState? getCurrentState(String userId) {
    try {
      final box = Hive.box<NotificationState>(_boxName);
      return box.get(userId);
    } catch (_) {
      return null;
    }
  }

  static String getCurrentType(NotificationState state) =>
      _pickTypeFromStep(state.contentType, state.patternStep);

  static int getCurrentIndex(NotificationState state, String type) {
    switch (type) {
      case 'quote':    return state.quoteIndex;
      case 'verse_en': return state.verseEnIndex;
      case 'verse_ta': return state.verseTaIndex;
      default:         return 0;
    }
  }
}