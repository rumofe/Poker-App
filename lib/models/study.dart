import 'package:hive/hive.dart';

part 'study.g.dart';

@HiveType(typeId: 1)
class Study extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late DateTime date;

  @HiveField(2)
  late int durationMinutes;

  @HiveField(3)
  late String area;

  @HiveField(4)
  String? what;

  @HiveField(5)
  String? insight;

  @HiveField(6)
  late DateTime createdAt;

  Study({
    required this.id,
    required this.date,
    required this.durationMinutes,
    required this.area,
    this.what,
    this.insight,
    required this.createdAt,
  });
}
