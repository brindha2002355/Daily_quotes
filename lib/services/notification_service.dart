// lib/services/notification_service.dart

import 'dart:math';
import 'dart:ui';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/notification_state.dart';
import '../view/widgets/app_navigator.dart';
import 'content_repository.dart';

class NotificationService {
  static const _boxName = 'notif_state';

  // ── INIT ──────────────────────────────────────────────────────────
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

  // // ── LISTENER ──────────────────────────────────────────────────────
  // static Future<void> startListening() async {
  //   await AwesomeNotifications().setListeners(
  //     onActionReceivedMethod: _onActionReceived,
  //   );
  // }
  //
  // @pragma('vm:entry-point')
  // static Future<void> _onActionReceived(ReceivedAction action) async {
  //   final payload = action.payload ?? {};
  //   AppNavigator.goToContent(
  //     type: payload['type'] ?? '',
  //     index: int.tryParse(payload['index'] ?? '0') ?? 0,
  //   );
  // }

  // ── STATE HELPERS ──────────────────────────────────────────────────

  // ── LISTENER ──────────────────────────────────────────────────────
  static bool _isListening = false;

  static Future<void> startListening() async {
    if (_isListening) return; // ✅ only once
    _isListening = true;
    await AwesomeNotifications().setListeners(
      onActionReceivedMethod: _onActionReceived,
    );
  }

  @pragma('vm:entry-point')
  static Future<void> _onActionReceived(ReceivedAction action) async {
    // ✅ ignore display/dismiss — only handle actual tap
    if (action.actionType != ActionType.Default) return;

    final payload = action.payload ?? {};
    final type  = payload['type'] ?? '';
    final index = int.tryParse(payload['index'] ?? '0') ?? 0;

    print('🔔 TAPPED type=$type index=$index');
    if (type.isEmpty) return;

    AppNavigator.goToContent(type: type, index: index);
  }


  static Box<NotificationState> get _box =>
      Hive.box<NotificationState>(_boxName);

  static NotificationState _getOrCreate(String userId) {
    final existing = _box.get(userId);
    if (existing != null) return existing;

    final rnd = Random(
      userId.hashCode.abs() ^ DateTime.now().millisecondsSinceEpoch,
    );
    final state = NotificationState(
      quoteIndex:   rnd.nextInt(ContentRepository.quoteCount),
      verseEnIndex: rnd.nextInt(ContentRepository.verseEnCount),
      verseTaIndex: rnd.nextInt(ContentRepository.verseTaCount),
      patternStep:  0,
      notifEnabled: true,
      contentType:  'quotes',
    );
    _box.put(userId, state);
    return state;
  }

  static Future<void> _save(String userId, NotificationState s) =>
      _box.put(userId, s);

  // ── PUBLIC: CURRENT STATE ──────────────────────────────────────────
  static NotificationState? getCurrentState(String userId) {
    try { return _box.get(userId); } catch (_) { return null; }
  }

  // ── PUBLIC: TODAY'S CONTENT ────────────────────────────────────────
  static Map<String, String> getTodayContent(String userId) {
    final state    = _getOrCreate(userId);
    final todayStr = _dateStr(DateTime.now());

    if (state.todayDate == todayStr && state.todayType != null) {
      return getContentForDisplay(state.todayType!, state.todayIndex ?? 0);
    }

    final type  = _resolveType(state.contentType);
    final index = _currentIndex(state, type);

    _advanceIndex(state, type);

    state.todayType  = type;
    state.todayIndex = index;
    state.todayDate  = todayStr;
    _box.put(userId, state);

    return getContentForDisplay(type, index);
  }

  // ── PUBLIC: SCHEDULE ───────────────────────────────────────────────
  // ✅ FIX 1: at least 7 future notifications இருக்கணும்,
  //           இல்லன்னா reschedule — expire ஆனாலும் refill ஆகும்
  static Future<void> scheduleForUser(String userId) async {
    final state = _getOrCreate(userId);
    if (!state.notifEnabled) return;

    final pending = await AwesomeNotifications().listScheduledNotifications();
    final baseId  = _baseId(userId);

    final futureCount = pending.where((n) {
      final id = n.content?.id;
      return id != null && id >= baseId && id < baseId + 30;
    }).length;

    if (futureCount >= 7) return; // போதுமான buffer உள்ளது

    await _cancelAll(userId);
    await _scheduleUpcoming(userId, state, days: 30);
  }

  // ── PUBLIC: UPDATE SETTINGS ────────────────────────────────────────
  static Future<void> updateSettings({
    required String userId,
    required bool   enabled,
    required String contentType,
  }) async {
    final state = _getOrCreate(userId);
    state.notifEnabled = enabled;
    state.contentType  = contentType;
    await _save(userId, state);

    await _cancelAll(userId);
    if (enabled) await _scheduleUpcoming(userId, state, days: 30);
  }

  // ── CORE: SCHEDULE 30 DAYS ─────────────────────────────────────────
  static Future<void> _scheduleUpcoming(
      String userId,
      NotificationState state, {
        required int days,
      }) async {
    final baseId = _baseId(userId);
    final now    = DateTime.now();

    DateTime startDay = DateTime(now.year, now.month, now.day);
    if (now.hour >= 6) startDay = startDay.add(const Duration(days: 1));

    int qIdx  = state.quoteIndex;
    int enIdx = state.verseEnIndex;
    int taIdx = state.verseTaIndex;

    for (int i = 0; i < days; i++) {
      final day  = startDay.add(Duration(days: i));
      final type = _resolveType(state.contentType);

      int index;
      switch (type) {
        case 'quote':
          index = qIdx;
          qIdx  = (qIdx + 1) % ContentRepository.quoteCount;
          break;
        case 'verse_en':
          index = enIdx;
          enIdx = (enIdx + 1) % ContentRepository.verseEnCount;
          break;
        case 'verse_ta':
          index = taIdx;
          taIdx = (taIdx + 1) % ContentRepository.verseTaCount;
          break;
        default:
          index = 0;
      }

      final notif = _buildNotifContent(type, index);

      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id:                 baseId + i,
          channelKey:         'daily_blessings',
          title:              notif['title']!,
          body:               notif['preview']!,
          notificationLayout: NotificationLayout.BigText,
          payload: {'type': type, 'index': '$index', 'userId': userId},
        ),
        schedule: NotificationCalendar(
          year:           day.year,
          month:          day.month,
          day:            day.day,
          hour:           6,
          minute:         0,
          second:         0,
          repeats:        false,
          allowWhileIdle: true,
          preciseAlarm:   true,
        ),
      );
    }

    state.quoteIndex   = qIdx;
    state.verseEnIndex = enIdx;
    state.verseTaIndex = taIdx;
    await _save(userId, state);
  }

  // ── CANCEL ────────────────────────────────────────────────────────
  static Future<void> _cancelAll(String userId) async {
    final baseId = _baseId(userId);
    for (int i = 0; i < 30; i++) {
      await AwesomeNotifications().cancel(baseId + i);
    }
  }

  // ── HELPERS ───────────────────────────────────────────────────────

  // ✅ FIX 2: Dart hashCode restart-க்கு மாறும் — fixed djb2 hash use பண்ணு
  static int _baseId(String userId) {
    int hash = 5381;
    for (final c in userId.codeUnits) {
      hash = ((hash << 5) + hash) + c;
    }
    return hash.abs() % 100000000; // always same across restarts
  }

  static String _resolveType(String contentType) {
    switch (contentType) {
      case 'quotes':
      case 'quote':    return 'quote';
      case 'verse_en': return 'verse_en';
      case 'verse_ta': return 'verse_ta';
      default:         return 'quote';
    }
  }

  static int _currentIndex(NotificationState state, String type) {
    switch (type) {
      case 'quote':    return state.quoteIndex;
      case 'verse_en': return state.verseEnIndex;
      case 'verse_ta': return state.verseTaIndex;
      default:         return 0;
    }
  }

  static void _advanceIndex(NotificationState state, String type) {
    switch (type) {
      case 'quote':
        state.quoteIndex =
            (state.quoteIndex + 1) % ContentRepository.quoteCount;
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
  }

  static String _dateStr(DateTime dt) => '${dt.year}-${dt.month}-${dt.day}';

  // ── NOTIFICATION CONTENT ───────────────────────────────────────────
  static Map<String, String> _buildNotifContent(String type, int index) {
    switch (type) {
      case 'quote':
        final q = ContentRepository.getQuote(index);
        return {
          'title':   '✨ Daily Meditation',
          'preview': q['preview'] as String,
        };
      case 'verse_en':
        final v = ContentRepository.getVerseEn(index);
        return {
          'title':   '📖 ${ContentRepository.formatVerseEnRef(v)}',
          'preview': v['preview'] as String,
        };
      case 'verse_ta':
        final v = ContentRepository.getVerseTa(index);
        return {
          'title':   '📖 ${ContentRepository.formatVerseTaRef(v)}',
          'preview': v['preview'] as String,
        };
      default:
        return {'title': '✨ Daily Blessing', 'preview': "Today's message"};
    }
  }

  // ── DISPLAY CONTENT ────────────────────────────────────────────────
  static Map<String, String> getContentForDisplay(String type, int index) {
    final t = _resolveType(type);
    switch (t) {
      case 'verse_en':
        final v = ContentRepository.getVerseEn(index);
        return {
          'title':     '📖 ${v['book']}',
          'full':      v['text'] as String,
          'book':      v['book'] as String,
          'chapter':   v['chapter'].toString(),
          'verse':     v['verse'].toString(),
          'reference': '${v['book']} ${v['chapter']}:${v['verse']}',
        };
      case 'verse_ta':
        final v = ContentRepository.getVerseTa(index);
        return {
          'title':     '📖 ${v['book']}',
          'full':      v['text'] as String,
          'book':      v['book'] as String,
          'chapter':   v['chapter'].toString(),
          'verse':     v['verse'].toString(),
          'reference': '${v['book']} ${v['chapter']}:${v['verse']}',
        };
      case 'quote':
      default:
        final q = ContentRepository.getQuote(index);
        return {
          'title':     '✨ Daily Quote',
          'full':      q['text'] as String,
          'book':      '',
          'chapter':   '',
          'verse':     '',
          'reference': q['section'] as String? ?? '',
        };
    }
  }


}