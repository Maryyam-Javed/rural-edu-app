import 'package:hive/hive.dart';

/// A local student profile. No email/password — matches PRD section 4:
/// "lightweight local-first identity (name + PIN, or teacher-issued code)".
class Student extends HiveObject {
  final String id; // client-generated UUID
  String name;
  String classCode;
  String pin; // simple 4-digit PIN, stored locally only, for profile switching
  final DateTime createdAt;

  Student({
    required this.id,
    required this.name,
    required this.classCode,
    required this.pin,
    required this.createdAt,
  });
}

/// Manual TypeAdapter — avoids needing build_runner / code generation,
/// so the project runs with a plain `flutter pub get`.
class StudentAdapter extends TypeAdapter<Student> {
  @override
  final int typeId = 0;

  @override
  Student read(BinaryReader reader) {
    final map = reader.readMap();
    return Student(
      id: map['id'] as String,
      name: map['name'] as String,
      classCode: map['classCode'] as String,
      pin: map['pin'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  @override
  void write(BinaryWriter writer, Student obj) {
    writer.writeMap({
      'id': obj.id,
      'name': obj.name,
      'classCode': obj.classCode,
      'pin': obj.pin,
      'createdAt': obj.createdAt.toIso8601String(),
    });
  }
}
