import 'package:flutter/foundation.dart';
import 'package:reminiss/core/enums/update_user_action.dart';
import 'package:reminiss/core/errors/exception.dart';
import 'package:reminiss/src/auth/data/models/local_user_model.dart';
import 'package:reminiss/src/auth/domain/entities/local_user.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AuthRemoteDataSource {
  const AuthRemoteDataSource();

  Future<void> forgotPassword(String email);
  Future<LocalUser> googleSignIn();
  Future<LocalUser> signIn({required String email, required String password});
  Future<String> signUp({
    required String email,
    required String fullName,
    required String password,
  });
  Future<void> updateUser({
    required UpdateUserAction action,
    required dynamic userData,
  });
}

class AuthRemoteDataSrcImpl extends AuthRemoteDataSource {
  const AuthRemoteDataSrcImpl({
    required Supabase supabase,
  }) : _supabase = supabase;

  final Supabase _supabase;

  @override
  Future<void> forgotPassword(String email) async {
    throw UnimplementedError();
  }

  @override
  Future<LocalUser> googleSignIn() async {
    throw UnimplementedError();
  }

  @override
  Future<LocalUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.session != null) {
        debugPrint('Signed in!');
      } else {
        debugPrint('Failed to sign in: ${response.user?.id}');
      }
      if (response.user == null) {
        throw const UserNotFoundException(message: 'No User Found');
      }
      final user = response.user!;

      debugPrint('user.userMetadata => ${user.userMetadata}');
      return LocalUserModel(
        uid: user.id,
        email: user.email ?? '',
        name: user.userMetadata?['fullName'] as String,
      );
    } on AuthException catch (e, s) {
      debugPrintStack(stackTrace: s);
      throw ServerException(message: e.message, statusCode: e.code ?? '400');
    } on ServerException catch (e, s) {
      debugPrintStack(stackTrace: s);
      throw ServerException(message: e.message);
    } catch (e, s) {
      debugPrintStack(stackTrace: s);
      throw Exception(e.toString());
    }
  }

  @override
  Future<String> signUp({
    required String email,
    required String fullName,
    required String password,
  }) async {
    try {
      await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        data: {'fullName': fullName},
        emailRedirectTo: 'reminiss://login-callback',
      );

      return 'Verfication link has been sent to this $email.';
    } catch (e, s) {
      debugPrintStack(stackTrace: s);
      if (kDebugMode) print('Unkown Exception Occurred is : $e');
      throw ServerException(message: e.toString(), statusCode: '505');
    }
  }

  @override
  Future<void> updateUser({
    required UpdateUserAction action,
    required dynamic userData,
  }) async {
    throw UnimplementedError();
  }
}
