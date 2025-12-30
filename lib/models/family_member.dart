import 'package:hive/hive.dart';

part 'family_member.g.dart';

@HiveType(typeId: 0)
class FamilyMember extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String relation;

  @HiveField(3)
  String imagePath; // local image path

  FamilyMember({
    required this.id,
    required this.name,
    required this.relation,
    required this.imagePath,
  });
}
