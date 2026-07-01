import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:opennutritracker/core/utils/hive_db_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SecureAppStorageProvider {
  static const _hiveEncryptionTag = "HiveEncryptionTag";

  Future<Uint8List> getHiveEncryptionKey() async {
    return _fallbackKeyFromPrefs();
  }

  Future<Uint8List> _fallbackKeyFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_hiveEncryptionTag);
    if (stored != null && stored.isNotEmpty) {
      return base64Url.decode(stored);
    }
    final newKeyList = HiveDBProvider.generateNewHiveEncryptionKey();
    await prefs.setString(_hiveEncryptionTag, base64UrlEncode(newKeyList));
    return Uint8List.fromList(newKeyList);
  }
}
