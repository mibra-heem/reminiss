import 'package:equatable/equatable.dart';
import 'package:reminiss/src/map/data/models/location_model.dart';

class Memory extends Equatable {
  const Memory({
    required this.userId,
    required this.title,
    required this.location,
    required this.date,
    this.uid,
    this.image,
    this.description,
  });

  Memory.empty()
    : this(
        userId: 'empty.uerId',
        title: 'empty.title',
        location: LocationModel.empty(),
        date: DateTime.now(),
      );

  final String? uid;
  final String userId;
  final String title;
  final DateTime date;
  final LocationModel location;
  final String? image;
  final String? description;

  @override
  List<Object?> get props => [
    uid,
    userId,
    title,
    location,
    date,
    image,
    description,
  ];

  @override
  String toString() {
    return 'Memory{uid: $uid, userId: $userId, title: $title, location: $location, '
        'date: $date, image: $image, description: $description }';
  }
}
