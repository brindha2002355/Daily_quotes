// services/notification_service.dart
import 'dart:ui';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/notification_state.dart';
import '../view/widgets/app_navigator.dart';
import 'content_repository.dart';


class NotificationService {
  static const _boxName = 'notif_state';

  // Pattern: 4 quotes → 1 EN verse → 4 quotes → 1 TA verse → repeat
  // [0,1,2,3] = quote, [4] = verse_en, [5,6,7,8] = quote, [9] = verse_ta
  // But: if user selected specific type in settings, use that ONLY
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
    await Hive.openBox<NotificationState>(_boxName);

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

    await AwesomeNotifications().isNotificationAllowed().then((allowed) async {
      if (!allowed) {
        await AwesomeNotifications().requestPermissionToSendNotifications();
      }
    });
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

  // ── GET STATE FOR USER ──────────────────────────────────────────
  static NotificationState _getState(String userId) {

    final box = Hive.box<NotificationState>(_boxName);

    final existing = box.get(userId);

    // Already user state irundha return
    if (existing != null) {
      return existing;
    }

    // NEW USER → different starting indexes
    final hash = userId.hashCode.abs();

    final state = NotificationState(
      quoteIndex: hash % ContentRepository.quoteCount,
      verseEnIndex: hash % ContentRepository.verseEnCount,
      verseTaIndex: hash % ContentRepository.verseTaCount,
      patternStep: 0,
      notifEnabled: true,
      contentType: 'quotes',
    );

    // save initial state
    box.put(userId, state);

    return state;
  }

  static Future<void> _saveState(String userId, NotificationState state) async {
    final box = Hive.box<NotificationState>(_boxName);
    await box.put(userId, state);
  }

  // ── SCHEDULE AFTER LOGIN/REGISTER ──────────────────────────────
  static Future<void> scheduleForUser(String userId) async {
    final state = _getState(userId);
    if (!state.notifEnabled) return;
    await _scheduleNext(userId, state);
  }

  // ── CANCEL (on logout) ──────────────────────────────────────────
  static Future<void> cancelForUser(String userId) async {
    // Use userId hashcode as notification ID
    final notifId = userId.hashCode.abs() % 2147483647;
    await AwesomeNotifications().cancel(notifId);
  }

  // ── UPDATE SETTINGS ─────────────────────────────────────────────
  static Future<void> updateSettings({
    required String userId,
    required bool enabled,
    required String contentType, // 'quotes' | 'verse_en' | 'verse_ta' | 'all'
  }) async {
    final state = _getState(userId);
    state.notifEnabled = enabled;
    state.contentType = contentType;
    await _saveState(userId, state);

    await cancelForUser(userId);
    if (enabled) {
      await _scheduleNext(userId, state);
    }
  }

  // ── CORE SCHEDULE LOGIC ─────────────────────────────────────────
  static Future<void> _scheduleNext(
      String userId, NotificationState state) async {

    // Determine content type based on user's setting
    final type = _pickType(state);
    final content = _buildContent(type, state, userId);
    final notifId = userId.hashCode.abs() % 2147483647;

    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: notifId,
        channelKey: 'daily_blessings',
        title: content['title']!,
        body: content['preview']!,   // short preview in notification
        notificationLayout: NotificationLayout.BigText,
        payload: {
          'type': type,
          'index': '${content['index']}',
          'userId': userId,
        },
      ),
      schedule: NotificationCalendar(
        hour: 6,
        minute: 0,
        second: 0,
        millisecond: 0,
        repeats: false, // ← false: one-shot, reschedule on display
        allowWhileIdle: true,
      ),
    );

    // Advance state for next day
    _advanceState(state, type);
    await _saveState(userId, state);
  }

  // ── PICK TYPE based on user setting ────────────────────────────
  static String _pickType(NotificationState state) {
    // If user locked to specific type
    if (state.contentType == 'quotes') return 'quote';
    if (state.contentType == 'verse_en') return 'verse_en';
    if (state.contentType == 'verse_ta') return 'verse_ta';

    // 'all' → follow default pattern
    return _defaultPattern[state.patternStep % _defaultPattern.length];
  }

  // ── BUILD CONTENT ───────────────────────────────────────────────
  static Map<String, String> _buildContent(
      String type, NotificationState state, String userId) {
    switch (type) {
      case 'quote':
        final q = ContentRepository.getQuote(state.quoteIndex);
        return {
          'title': '✨ Daily Meditation',
          'preview': q['preview'] as String, // ✅ 2 words மட்டும்
          'full': q['text'] as String,
          'index': '${state.quoteIndex}',
        };

      case 'verse_en':
        final v = ContentRepository.getVerseEn(state.verseEnIndex);
        return {
          'title': '📖 ${ContentRepository.formatVerseEnRef(v)}',
          'preview': v['preview'] as String, // ✅ 2 words மட்டும்
          'full': v['text'] as String,
          'index': '${state.verseEnIndex}',
        };

      case 'verse_ta':
        final v = ContentRepository.getVerseTa(state.verseTaIndex);
        return {
          'title': '📖 ${ContentRepository.formatVerseTaRef(v)}',
          'preview': v['preview'] as String, // ✅ 2 words மட்டும்
          'full': v['text'] as String,
          'index': '${state.verseTaIndex}',
        };
      // case 'quote':
      //   final q = ContentRepository.getQuote(state.quoteIndex);
      //   final text = q['text'] as String;
      //   return {
      //     'title': '✨ Daily Meditation',
      //     // First few words as preview
      //     'preview': _firstWords(text, 12),
      //     'full': text,
      //     'index': '${state.quoteIndex}',
      //   };
      //
      // case 'verse_en':
      //   final v = ContentRepository.getVerseEn(state.verseEnIndex);
      //   final ref = ContentRepository.formatVerseEnRef(v);
      //   final text = v['text'] as String;
      //   return {
      //     'title': '📖 $ref',
      //     'preview': _firstWords(text, 12),
      //     'full': text,
      //     'index': '${state.verseEnIndex}',
      //   };
      //
      // case 'verse_ta':
      //   final v = ContentRepository.getVerseTa(state.verseTaIndex);
      //   final ref = ContentRepository.formatVerseTaRef(v);
      //   final text = v['text'] as String;
      //   return {
      //     'title': '📖 $ref',
      //     'preview': _firstWords(text, 12),
      //     'full': text,
      //     'index': '${state.verseTaIndex}',
      //   };

      default:
        return {
          'title': '✨ Daily Blessing',
          'preview': 'Tap to read today\'s message',
          'full': '',
          'index': '0',
        };
    }
  }

  // ── ADVANCE INDEXES ─────────────────────────────────────────────
  static void _advanceState(NotificationState state, String type) {
    switch (type) {
      case 'quote':
        state.quoteIndex = (state.quoteIndex + 1) % ContentRepository.quoteCount;
        break;
      case 'verse_en':
        state.verseEnIndex =
            (state.verseEnIndex + 1) % ContentRepository.verseEnCount;
        break;
      case 'verse_ta':
        state.verseTaIndex =
            (state.verseTaIndex + 1) % ContentRepository.verseTaCount;
        break;
    }
    // Advance pattern step only for 'all' mode
    state.patternStep = (state.patternStep + 1) % _defaultPattern.length;
  }

  // ── GET CONTENT BY TYPE+INDEX (for HomeScreen display) ──────────
  static Map<String, String> getContentForDisplay(String type, int index) {
    switch (type) {
      case 'quote':
        final q = ContentRepository.getQuote(index);
        return {
          'title': '✨ Daily Meditation',
          'reference': 'Meditation #${q['number']}',
          'section': q['section'] ?? '',
          'full': q['text'] as String,
        };
      case 'verse_en':
        final v = ContentRepository.getVerseEn(index);
        return {
          'title': '📖 ${ContentRepository.formatVerseEnRef(v)}',
          'reference': ContentRepository.formatVerseEnRef(v),
          'section': '',
          'full': v['text'] as String,
        };
      case 'verse_ta':
        final v = ContentRepository.getVerseTa(index);
        return {
          'title': '📖 ${ContentRepository.formatVerseTaRef(v)}',
          'reference': ContentRepository.formatVerseTaRef(v),
          'section': '',
          'full': v['text'] as String,
        };
      default:
        return {'title': '', 'reference': '', 'section': '', 'full': ''};
    }
  }
// ── FOR HOMESCREEN DIRECT OPEN ──────────────────────────────────
  static NotificationState? getCurrentState(String userId) {
    try {
      final box = Hive.box<NotificationState>(_boxName);
      return box.get(userId);
    } catch (_) {
      return null;
    }
  }

  static String getCurrentType(NotificationState state) {
    return _pickType(state);
  }

  static int getCurrentIndex(NotificationState state, String type) {
    switch (type) {
      case 'quote':    return state.quoteIndex;
      case 'verse_en': return state.verseEnIndex;
      case 'verse_ta': return state.verseTaIndex;
      default:         return 0;
    }
  }


  // ── HELPER ──────────────────────────────────────────────────────
  static String _firstWords(String text, int wordCount) {
    final words = text.split(' ');
    if (words.length <= wordCount) return text;
    return '${words.take(wordCount).join(' ')}...';
  }
}