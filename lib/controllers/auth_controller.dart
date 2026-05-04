import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/database/app_database.dart';

class AuthController extends ChangeNotifier {
  final SharedPreferences _prefs;
  final AppDatabase _db;

  bool _isLoggedIn = false;
  bool _isGuest = false;
  String _phone = '';
  int? _shopId;
  String _shopName = '';
  String _ownerName = '';

  AuthController(this._prefs, this._db) {
    _loadFromPrefs();
  }

  bool get isLoggedIn => _isLoggedIn;
  bool get isGuest => _isGuest;
  bool get hasShop => _shopId != null;
  String get phone => _phone;
  int? get shopId => _shopId;
  String get shopName => _shopName;
  String get ownerName => _ownerName;

  void _loadFromPrefs() {
    _isLoggedIn = _prefs.getBool('isLoggedIn') ?? false;
    _isGuest = _prefs.getBool('isGuest') ?? false;
    _phone = _prefs.getString('phone') ?? '';
    _shopId = _prefs.getInt('shopId');
    _shopName = _prefs.getString('shopName') ?? '';
    _ownerName = _prefs.getString('ownerName') ?? '';
  }

  /// Logs in with a phone number.
  /// If a shop already exists for this number in the DB, it is restored
  /// automatically so the user lands on home with all their data intact.
  /// Returns true if an existing shop was found (returning user).
  Future<bool> loginWithPhone(String phone) async {
    _phone = phone;
    _isLoggedIn = true;
    _isGuest = false;

    await _prefs.setString('phone', phone);
    await _prefs.setBool('isLoggedIn', true);
    await _prefs.setBool('isGuest', false);

    // Look up existing shop for this phone number
    final existingShop = await _db.shopDao.getShopByPhone(phone);
    if (existingShop != null) {
      _shopId = existingShop.id;
      _shopName = existingShop.shopName;
      _ownerName = existingShop.ownerName;
      await _prefs.setInt('shopId', existingShop.id);
      await _prefs.setString('shopName', existingShop.shopName);
      await _prefs.setString('ownerName', existingShop.ownerName);
      notifyListeners();
      return true; // returning user — has shop
    }

    // New user — clear any stale shop data from prefs
    _shopId = null;
    _shopName = '';
    _ownerName = '';
    await _prefs.remove('shopId');
    await _prefs.remove('shopName');
    await _prefs.remove('ownerName');
    notifyListeners();
    return false; // new user — needs shop setup
  }

  Future<void> continueAsGuest() async {
    _isGuest = true;
    _isLoggedIn = true;
    _phone = '';
    _shopId = null;
    _shopName = '';
    _ownerName = '';
    await _prefs.setBool('isGuest', true);
    await _prefs.setBool('isLoggedIn', true);
    await _prefs.remove('shopId');
    await _prefs.remove('shopName');
    await _prefs.remove('ownerName');
    await _prefs.remove('phone');
    notifyListeners();
  }

  Future<void> saveShopDetails({
    required int shopId,
    required String shopName,
    required String ownerName,
  }) async {
    _shopId = shopId;
    _shopName = shopName;
    _ownerName = ownerName;
    await _prefs.setInt('shopId', shopId);
    await _prefs.setString('shopName', shopName);
    await _prefs.setString('ownerName', ownerName);
    notifyListeners();
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    _isGuest = false;
    _phone = '';
    _shopId = null;
    _shopName = '';
    _ownerName = '';

    await _prefs.remove('isLoggedIn');
    await _prefs.remove('isGuest');
    await _prefs.remove('phone');
    await _prefs.remove('shopId');
    await _prefs.remove('shopName');
    await _prefs.remove('ownerName');
    notifyListeners();
  }
}
