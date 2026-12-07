import 'package:reminiss/core/enums/update_user_action.dart';
import 'package:reminiss/core/utils/typedef.dart';
import 'package:reminiss/src/auth/domain/entities/local_user.dart';

abstract interface class AuthRepo{

  const AuthRepo();

  RFuture<void> forgotPassword(String email);
  RFuture<LocalUser> googleSignIn();
  RFuture<LocalUser> signIn({
    required String email,
    required String password,
  });
  RFuture<String> signUp({
    required String email,
    required String fullName,
    required String password,
  });
  RFuture<void> updateUser({
    required UpdateUserAction action,
    dynamic userData,
  });
  RFuture<void> cacheUserData(LocalUser user);
  RFuture<LocalUser> getUserCachedData();

}
