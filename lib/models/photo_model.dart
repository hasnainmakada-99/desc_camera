import 'package:hive/hive.dart';

part 'photo_model.g.dart';

@HiveType(typeId: 0)
class PhotoModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String filePath;

  @HiveField(2)
  final String note;

  @HiveField(3)
  final DateTime createdAt;

  @HiveField(4)
  final bool isFrontCamera;

  PhotoModel({
    required this.id,
    required this.filePath,
    required this.note,
    required this.createdAt,
    this.isFrontCamera = false,
  });

  PhotoModel copyWith({
    String? id,
    String? filePath,
    String? note,
    DateTime? createdAt,
    bool? isFrontCamera,
  }) {
    return PhotoModel(
      id: id ?? this.id,
      filePath: filePath ?? this.filePath,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      isFrontCamera: isFrontCamera ?? this.isFrontCamera,
    );
  }
}
