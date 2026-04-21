import 'package:hive/hive.dart';

part 'session.g.dart';

@HiveType(typeId: 0)
class Session extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late DateTime date;

  @HiveField(2)
  late String type;

  @HiveField(3)
  String? volume;

  @HiveField(4)
  double? result;

  @HiveField(5)
  late int tilt;

  @HiveField(6)
  String? grade;

  @HiveField(7)
  String? notes;

  @HiveField(8)
  late DateTime createdAt;

  Session({
    required this.id,
    required this.date,
    required this.type,
    this.volume,
    this.result,
    required this.tilt,
    this.grade,
    this.notes,
    required this.createdAt,
  });
}
