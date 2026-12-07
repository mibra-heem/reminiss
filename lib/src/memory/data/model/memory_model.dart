import 'package:reminiss/core/utils/typedef.dart';
import 'package:reminiss/src/map/data/models/location_model.dart';
import 'package:reminiss/src/memory/domain/entity/memory_entity.dart';

class MemoryModel extends Memory {
  const MemoryModel({
    required super.userId,
    required super.title,
    required super.location,
    required super.date,
    super.uid,
    super.image,
    super.description,
  });

  MemoryModel.empty() : super.empty();

  MemoryModel.fromJson(SDMap map)
    : super(
        uid: map['uid'] as String?,
        userId: map['user_id'] as String,
        title: map['title'] as String,
        location: map['location'] != null
            ? LocationModel.fromJson(map['location'] as SDMap)
            : LocationModel.empty(),
        date: map['date'] != null
            ? DateTime.parse(map['date'] as String)
            : DateTime.now(),
        image: map['image'] as String?,
        description: map['description'] as String?,
      );

  MemoryModel copyWith({
    String? uid,
    String? userId,
    String? title,
    DateTime? date,
    LocationModel? location,
    String? image,
    String? description,
  }) {
    return MemoryModel(
      uid: uid ?? this.uid,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      image: image ?? this.image,
      location: location ?? this.location,
      date: date ?? this.date,
      description: description ?? this.description,
    );
  }

  SDMap toMap() {
    return {
      'user_id': userId,
      'title': title,
      'image': image,
      'date': date.toIso8601String(),
      'location': location.toJson(),
      'description': description,
    };
  }
}
