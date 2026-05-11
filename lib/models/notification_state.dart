import 'package:hive/hive.dart';

part 'notification_state.g.dart';

@HiveType(typeId: 3)
class NotificationState extends HiveObject {

  @HiveField(0)
  int quoteIndex;

  @HiveField(1)
  int verseEnIndex;

  @HiveField(2)
  int verseTaIndex;

  @HiveField(3)
  int patternStep;

  @HiveField(4)
  bool notifEnabled;

  @HiveField(5)
  String contentType;

  @HiveField(6)
  String? lastType;

  @HiveField(7)
  int? lastIndex;

  @HiveField(8)
  String? lastScheduledDate;

  // ✅ New fields — today's content (same all day)
  @HiveField(9)
  String? todayType;

  @HiveField(10)
  int? todayIndex;

  @HiveField(11)
  String? todayDate; // 'yyyy-M-d' format

  NotificationState({
    this.quoteIndex = 0,
    this.verseEnIndex = 0,
    this.verseTaIndex = 0,
    this.patternStep = 0,
    this.notifEnabled = true,
    this.contentType = 'verse_en',
    this.lastType,
    this.lastIndex,
    this.lastScheduledDate,
    // ✅ new
    this.todayType,
    this.todayIndex,
    this.todayDate,
  });
}