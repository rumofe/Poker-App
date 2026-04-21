import 'package:hive/hive.dart';

part 'backlog_item.g.dart';

@HiveType(typeId: 2)
class BacklogItem extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String text;

  @HiveField(2)
  late String area;

  @HiveField(3)
  late String priority;

  @HiveField(4)
  late bool done;

  @HiveField(5)
  late DateTime createdAt;

  @HiveField(6)
  DateTime? doneAt;

  BacklogItem({
    required this.id,
    required this.text,
    required this.area,
    required this.priority,
    required this.done,
    required this.createdAt,
    this.doneAt,
  });
}
