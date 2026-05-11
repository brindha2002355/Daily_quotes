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

  NotificationState({
    this.quoteIndex = 0,
    this.verseEnIndex = 0,
    this.verseTaIndex = 0,
    this.patternStep = 0,
    this.notifEnabled = true,
    this.contentType = 'quotes',
  });
}