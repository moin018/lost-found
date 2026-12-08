import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_user.dart';
import '../models/item_report.dart';

/// Local, free data source (browser localStorage on web, device storage on mobile).
class Storage {
  static late SharedPreferences _p;
  static const _usersKey = 'users';
  static const _itemsKey = 'items';
  static const _sessionKey = 'session_user_id';

  static Future<void> init() async {
    _p = await SharedPreferences.getInstance();
  }

  // ---- users ----
  static List<AppUser> users() {
    final raw = _p.getString(_usersKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => AppUser.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<bool> saveUsers(List<AppUser> list) =>
      _p.setString(_usersKey, jsonEncode(list.map((u) => u.toJson()).toList()));

  // ---- items ----
  static List<ItemReport> items() {
    final raw = _p.getString(_itemsKey);
    if (raw == null) return [];
    final list = (jsonDecode(raw) as List)
        .map((e) => ItemReport.fromJson(e as Map<String, dynamic>))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  static Future<bool> _saveItems(List<ItemReport> list) async {
    try {
      return await _p.setString(
          _itemsKey, jsonEncode(list.map((i) => i.toJson()).toList()));
    } catch (_) {
      return false; // storage full
    }
  }

  /// Save a lost/found report (contact info is stored with it - Task 4.1.1).
  static Future<bool> addItem(ItemReport item) async =>
      _saveItems(items()..add(item));

  /// Task 4.2.2 / 4.2.3 - mark a report as resolved. Only the creator can do
  /// this. Returns the updated report, or null if not allowed / failed.
  static Future<ItemReport?> markResolved(String id, String requesterId) async {
    final list = items();
    final idx = list.indexWhere((i) => i.id == id);
    if (idx < 0) return null;
    final cur = list[idx];
    if (cur.ownerId != requesterId || cur.resolved) return null;
    final updated = cur.copyWith(resolved: true, resolvedAt: DateTime.now());
    list[idx] = updated;
    return await _saveItems(list) ? updated : null;
  }

  // ---- session ----
  static String? get sessionUserId => _p.getString(_sessionKey);
  static Future<void> setSession(String? id) async {
    if (id == null) {
      await _p.remove(_sessionKey);
    } else {
      await _p.setString(_sessionKey, id);
    }
  }
}

class AuthService {
  static String hash(String password, String email) =>
      sha256.convert(utf8.encode('${email.toLowerCase()}:$password')).toString();

  /// Returns an error message, or null on success.
  static Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final mail = email.trim().toLowerCase();
    final users = Storage.users();
    if (users.any((u) => u.email == mail)) {
      return 'An account with this email already exists';
    }
    users.add(AppUser(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      email: mail,
      passwordHash: hash(password, mail),
    ));
    final ok = await Storage.saveUsers(users);
    return ok ? null : 'Could not save account. Storage may be full.';
  }

  static Future<AppUser?> login(String email, String password) async {
    final mail = email.trim().toLowerCase();
    for (final u in Storage.users()) {
      if (u.email == mail && u.passwordHash == hash(password, mail)) {
        await Storage.setSession(u.id);
        return u;
      }
    }
    return null;
  }

  static Future<void> logout() => Storage.setSession(null);

  static AppUser? currentUser() {
    final id = Storage.sessionUserId;
    if (id == null) return null;
    for (final u in Storage.users()) {
      if (u.id == id) return u;
    }
    return null;
  }
}
