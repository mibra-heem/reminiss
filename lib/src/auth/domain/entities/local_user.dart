import 'package:equatable/equatable.dart';

class LocalUser extends Equatable {
  const LocalUser({
    required this.uid,
    required this.email,
    required this.name,
    this.image,
    this.bio,
  });

  const LocalUser.empty() : this(email: '', name: '', uid: '', bio: '');

  final String uid;
  final String name;
  final String email;
  final String? image;
  final String? bio;

  @override
  List<Object?> get props => [uid, email, name, image, bio];

  @override
  String toString() {
    return 'LocalUser{id: $uid, email: $email, bio: $bio, '
        'name: $name, image: $image}';
  }
}
