import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/data/converters/firestore_converters.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/user_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';

/// User-scoped SharedPreferences JSON warm cache enabling instant cold-start
/// rendering via stale-while-revalidate streams.
class LocalCacheService {
  LocalCacheService(this._prefs);

  final SharedPreferences? _prefs;

  static const String keyPrefix = 'warm_cache_v1_';
  static const int defaultMaxCachedTasks = 50;

  String _userKey(String uid) => '$keyPrefix${uid}_user';
  String _workspacesKey(String uid) => '$keyPrefix${uid}_workspaces';
  String _tasksKey(String uid, String scopeKey) =>
      '$keyPrefix${uid}_tasks_$scopeKey';

  /// Saves [value] unless it is what is stored already: every write goes to
  /// disk, and the first live data usually equals what was cached.
  static Future<void> _write(
    SharedPreferences prefs,
    String key,
    String value,
  ) async {
    if (prefs.getString(key) == value) return;
    await prefs.setString(key, value);
  }

  UserModel? readUser(String uid) {
    final prefs = _prefs;
    if (prefs == null || uid.isEmpty) return null;
    try {
      final raw = prefs.getString(_userKey(uid));
      if (raw == null || raw.isEmpty) return null;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return UserModel(
        uid: map['uid'] as String? ?? uid,
        email: map['email'] as String? ?? '',
        displayName: map['displayName'] as String? ?? '',
        pfp: map['pfp'] as String?,
        dob: map['dob'] is String
            ? DateTime.tryParse(map['dob'] as String)
            : null,
        createdAt: map['createdAt'] is String
            ? DateTime.tryParse(map['createdAt'] as String)
            : null,
      );
    } catch (e) {
      debugPrint('LocalCacheService.readUser skipped: $e');
      return null;
    }
  }

  Future<void> saveUser(String uid, UserModel user) async {
    final prefs = _prefs;
    if (prefs == null || uid.isEmpty) return;
    try {
      final encoded = jsonEncode({
        'uid': user.uid,
        'email': user.email,
        'displayName': user.displayName,
        'pfp': user.pfp,
        'dob': user.dob?.toIso8601String(),
        'createdAt': user.createdAt?.toIso8601String(),
      });
      await _write(prefs, _userKey(uid), encoded);
    } catch (e) {
      debugPrint('LocalCacheService.saveUser error: $e');
    }
  }

  List<WorkspaceModel>? readWorkspaces(String uid) {
    final prefs = _prefs;
    if (prefs == null || uid.isEmpty) return null;
    try {
      final raw = prefs.getString(_workspacesKey(uid));
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => WorkspaceModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      debugPrint('LocalCacheService.readWorkspaces skipped: $e');
      return null;
    }
  }

  Future<void> saveWorkspaces(
    String uid,
    List<WorkspaceModel> workspaces,
  ) async {
    final prefs = _prefs;
    if (prefs == null || uid.isEmpty) return;
    try {
      final list = workspaces.map((w) => _sanitizeValue(w.toJson())).toList();
      await _write(prefs, _workspacesKey(uid), jsonEncode(list));
    } catch (e) {
      debugPrint('LocalCacheService.saveWorkspaces error: $e');
    }
  }

  List<TaskModel>? readTasks(String uid, String scopeKey) {
    final prefs = _prefs;
    if (prefs == null || uid.isEmpty) return null;
    try {
      final raw = prefs.getString(_tasksKey(uid, scopeKey));
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => TaskModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      debugPrint('LocalCacheService.readTasks skipped: $e');
      return null;
    }
  }

  Future<void> saveTasks(
    String uid,
    String scopeKey,
    List<TaskModel> tasks, {
    int maxItems = defaultMaxCachedTasks,
  }) async {
    final prefs = _prefs;
    if (prefs == null || uid.isEmpty) return;
    try {
      final capped = tasks.length > maxItems
          ? tasks.sublist(0, maxItems)
          : tasks;
      final list = capped.map((t) => _sanitizeValue(t.toJson())).toList();
      await _write(prefs, _tasksKey(uid, scopeKey), jsonEncode(list));
    } catch (e) {
      debugPrint('LocalCacheService.saveTasks error: $e');
    }
  }

  Future<void> clearForUser(String uid) async {
    final prefs = _prefs;
    if (prefs == null || uid.isEmpty) return;
    final prefix = '$keyPrefix${uid}_';
    for (final key in prefs.getKeys().toList()) {
      if (key.startsWith(prefix)) {
        await prefs.remove(key);
      }
    }
  }

  Future<void> clearAll() async {
    final prefs = _prefs;
    if (prefs == null) return;
    for (final key in prefs.getKeys().toList()) {
      if (key.startsWith(keyPrefix)) {
        await prefs.remove(key);
      }
    }
  }

  /// Prepends a warm cached value before live updates and writes back fresh
  /// data. Live data equal to the cached value is not given again.
  static Stream<T> staleWhileRevalidate<T>({
    required T? Function() readCached,
    required Future<void> Function(T data) writeCache,
    required Stream<T> live,
  }) {
    final cached = readCached();
    final updatedLive = live.doOnData((data) {
      unawaited(writeCache(data));
    });
    if (cached != null) {
      return Rx.concat([Stream.value(cached), updatedLive]).distinctByValue();
    }
    return updatedLive;
  }

  static dynamic _sanitizeValue(dynamic value) {
    if (value is Timestamp) return value.toDate().toIso8601String();
    if (value is DateTime) return value.toIso8601String();
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), _sanitizeValue(v)));
    }
    if (value is List) {
      return value.map(_sanitizeValue).toList();
    }
    return value;
  }
}
