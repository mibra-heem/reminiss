import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:reminiss/core/config/storage_config.dart';
import 'package:reminiss/core/errors/exception.dart';
import 'package:reminiss/core/services/dependency_injection.dart';
import 'package:reminiss/core/utils/typedef.dart';
import 'package:reminiss/src/auth/data/models/local_user_model.dart';
import 'package:reminiss/src/auth/domain/entities/local_user.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AuthLocalDataSource {
  const AuthLocalDataSource();

  Future<void> cacheUserData(LocalUser user);
  Future<LocalUser> getUserCachedData();
}

class AuthLocalDataSrcImpl implements AuthLocalDataSource {
  const AuthLocalDataSrcImpl({required SharedPreferences prefs})
    : _prefs = prefs;

  final SharedPreferences _prefs;

  @override
  Future<void> cacheUserData(LocalUser user) async {
    try {
      await _prefs.setString(
        StorageConfig.user + user.uid,
        jsonEncode((user as LocalUserModel).toMap()),
      );
    } catch (e, s) {
      debugPrintStack(stackTrace: s);
      throw CacheException(
        message: e.toString(),
        statusCode: 'user-data-caching-failed',
      );
    }
  }

  @override
  Future<LocalUser> getUserCachedData() async {
    try {
      final currentUser = sl<Supabase>().client.auth.currentUser;
      if (currentUser != null) {
        final userData = _prefs.getString(StorageConfig.user + currentUser.id);
        print('UserData => $userData');
        final user = SDMap.from(jsonDecode(userData ?? '') as Map);
        return LocalUserModel.fromMap(user);
      }
      return const LocalUserModel.empty();
    } catch (e, s) {
      debugPrintStack(stackTrace: s);
      throw CacheException(
        message: e.toString(),
        statusCode: 'get-user-cache-failed',
      );
    }
  }
}
