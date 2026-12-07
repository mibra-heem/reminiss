import 'package:reminiss/core/utils/typedef.dart';
import 'package:reminiss/src/auth/domain/entities/local_user.dart';

class LocalUserModel extends LocalUser{
  const LocalUserModel({
    required super.uid, 
    required super.email, 
    required super.name, 
    super.image,
    super.bio,
  });

  const LocalUserModel.empty() : super.empty();

  LocalUserModel.fromMap(SDMap map) : super(
    uid:  map['uid'] as String,
    email: map['email'] as String,
    name: map['fullName'] as String,
    image: map['image'] as String?,
    bio: map['bio'] as String?,
  );

  LocalUserModel copyWith({
    String? uid, 
    String? email,
    String? name, 
    String? image,
    String? bio,
  }){
    return LocalUserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email, 
      name: name ?? this.name,
      image: image ?? this.image,
      bio: bio ?? this.bio,
    );
  }

  SDMap toMap(){
    return {
      'uid' : uid,
      'email' : email,
      'fullName' : name,
      'image' : image,
      'bio' : bio,
    };
  }

}
