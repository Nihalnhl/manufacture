import 'package:hive/hive.dart';

part 'models.g.dart';

@HiveType(typeId: 0)
class HiveProduct extends HiveObject {
  @HiveField(0)
  int id;

  @HiveField(1)
  String name;

  HiveProduct({required this.id, required this.name});
}

@HiveType(typeId: 1)
class HiveWorkCenter extends HiveObject {
  @HiveField(0)
  int id;

  @HiveField(1)
  String name;

  HiveWorkCenter({required this.id, required this.name});
}

@HiveType(typeId: 2)
class HiveBom extends HiveObject {
  @HiveField(0)
  int id;

  @HiveField(1)
  String name;

  HiveBom({required this.id, required this.name});
}

@HiveType(typeId: 3)
class HiveUserModel extends HiveObject {
  @HiveField(0)
  int id;

  @HiveField(1)
  String name;

  HiveUserModel({required this.id, required this.name});
}