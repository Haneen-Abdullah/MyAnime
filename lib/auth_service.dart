import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends ChangeNotifier {
  static final AuthService instance = AuthService._();

  AuthService._();

  SharedPreferences? _prefs;
  String? currentUser;

  static const String _accountsKey = 'accounts';
  static const String _currentUserKey = 'currentUser';

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    currentUser = _prefs!.getString(_currentUserKey);
  }

  Future<String> signUp(String username, String password) async {
    final accounts = _getAccounts();

    if (accounts.containsKey(username)) {
      return 'Username already exists';
    }

    accounts[username] = password;

    await _prefs!.setString(_accountsKey, jsonEncode(accounts));

    return 'Account created';
  }

  Future<String> login(String username, String password) async {
    final accounts = _getAccounts();

    if (accounts[username] != password) {
      return 'Wrong username or password';
    }

    currentUser = username;
    await _prefs!.setString(_currentUserKey, username);

    notifyListeners();

    return 'Success';
  }

  Future<void> logout() async {
    currentUser = null;
    await _prefs!.remove(_currentUserKey);
    notifyListeners();
  }


  String get _favouritesKey => 'favourites_$currentUser';


  List<String> getFavourites() {
    if (currentUser == null) return [];

    return _prefs!.getStringList(_favouritesKey) ?? [];
  }

  bool isFavourite(String id) {
    return getFavourites().contains(id);
  }

  // Add an anime to favourites
  Future<void> addFavourite(String id) async {
    if (currentUser == null) return;

    final favourites = getFavourites();

    if (!favourites.contains(id)) {
      favourites.add(id);
      await _prefs!.setStringList(_favouritesKey, favourites);
    }
  }


  Future<void> removeFavourite(String id) async {
    if (currentUser == null) return;

    final favourites = getFavourites();

    favourites.remove(id);

    await _prefs!.setStringList(_favouritesKey, favourites);
  }

  Map<String, dynamic> _getAccounts() {
    final data = _prefs!.getString(_accountsKey);

    if (data == null) return {};

    return Map<String, dynamic>.from(jsonDecode(data));
  }
}