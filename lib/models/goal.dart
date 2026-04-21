import 'package:hive/hive.dart';

part 'goal.g.dart';

@HiveType(typeId: 3)
class Goal extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String title;

  @HiveField(2)
  String? description;

  @HiveField(3)
  late String area;

  @HiveField(4)
  late double hours;

  @HiveField(5)
  late DateTime createdAt;

  @HiveField(6)
  DateTime? archivedAt;

  Goal({
    required this.id,
    required this.title,
    this.description,
    required this.area,
    required this.hours,
    required this.createdAt,
    this.archivedAt,
  });
}
