import 'package:flutter/material.dart';
import 'package:reminiss/core/config/storage_config.dart';
import 'package:reminiss/core/errors/exception.dart';
import 'package:reminiss/core/services/dependency_injection.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class ThemeLocalDataSrc {
  const ThemeLocalDataSrc();

  Future<int> loadThemeMode();
  Future<void> cacheThemeMode(int index);
}

class ThemeLocalDataSrcImpl implements ThemeLocalDataSrc {
  const ThemeLocalDataSrcImpl({required SharedPreferences prefs})
    : _prefs = prefs;

  final SharedPreferences _prefs;

  @override
  Future<void> cacheThemeMode(int index) async {
    try {
      final user = sl<Supabase>().client.auth.currentUser;

      if (user != null) {
        final id = user.id;
        await _prefs.setInt(StorageConfig.theme + id, index);
      }
    } catch (e, s) {
      debugPrintStack(stackTrace: s);
      throw CacheException(
        message: e.toString(),
        statusCode: 'cache-theme-mode-failed',
      );
    }
  }

  @override
  Future<int> loadThemeMode() async {
    try {
      final user = sl<Supabase>().client.auth.currentUser;
      if (user != null) {
        if (_prefs.containsKey(StorageConfig.theme + user.id)) {
          final index = _prefs.getInt(StorageConfig.theme + user.id)! as int;
          return index;
        }
      }
      return ThemeMode.system.index;
    } catch (e, s) {
      debugPrintStack(stackTrace: s);
      throw CacheException(
        message: e.toString(),
        statusCode: 'load-theme-mode-failed',
      );
    }
  }
}
