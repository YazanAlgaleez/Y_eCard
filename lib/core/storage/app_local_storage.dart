import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/store/models/order_model.dart';

/// Central local storage service using [SharedPreferences] with safe fallback handling.
class AppLocalStorage {
  static const String _themeModeKey = 'app_theme_mode';
  static const String _localeCodeKey = 'app_locale_code';
  static const String _ordersKey = 'app_order_history';
  static const String _lastPrinterMacKey = 'app_last_printer_mac';
  static const String _lastPrinterNameKey = 'app_last_printer_name';

  final SharedPreferences _prefs;

  const AppLocalStorage(this._prefs);

  /// Initializes and returns an instance of [AppLocalStorage].
  static Future<AppLocalStorage> init() async {
    final prefs = await SharedPreferences.getInstance();
    return AppLocalStorage(prefs);
  }

  // ==================== Theme Mode ====================

  /// Saves the user's preferred [ThemeMode].
  Future<bool> saveThemeMode(ThemeMode mode) async {
    try {
      return await _prefs.setString(_themeModeKey, mode.name);
    } catch (e, stackTrace) {
      debugPrint('[AppLocalStorage] saveThemeMode failed: $e\n$stackTrace');
      return false;
    }
  }

  /// Retrieves the saved [ThemeMode] with a default of [ThemeMode.light].
  ThemeMode getThemeMode() {
    try {
      final savedString = _prefs.getString(_themeModeKey);
      if (savedString == null) return ThemeMode.light;

      return ThemeMode.values.firstWhere(
        (mode) => mode.name == savedString,
        orElse: () => ThemeMode.light,
      );
    } catch (e, stackTrace) {
      debugPrint('[AppLocalStorage] getThemeMode failed: $e\n$stackTrace');
      return ThemeMode.light;
    }
  }

  // ==================== Locale ====================

  /// Saves the user's preferred language code (`ar` or `en`).
  Future<bool> saveLocaleCode(String code) async {
    try {
      return await _prefs.setString(_localeCodeKey, code);
    } catch (e, stackTrace) {
      debugPrint('[AppLocalStorage] saveLocaleCode failed: $e\n$stackTrace');
      return false;
    }
  }

  /// Retrieves the saved language code with a default of `ar`.
  String getLocaleCode() {
    try {
      final saved = _prefs.getString(_localeCodeKey);
      if (saved == 'ar' || saved == 'en') return saved!;
      return 'ar';
    } catch (e, stackTrace) {
      debugPrint('[AppLocalStorage] getLocaleCode failed: $e\n$stackTrace');
      return 'ar';
    }
  }

  // ==================== Order History ====================

  /// Saves a list of [OrderModel] to persistent local storage.
  Future<bool> saveOrders(List<OrderModel> orders) async {
    try {
      final jsonList = orders.map((order) => order.toJson()).toList();
      final encoded = jsonEncode(jsonList);
      return await _prefs.setString(_ordersKey, encoded);
    } catch (e, stackTrace) {
      debugPrint('[AppLocalStorage] saveOrders failed: $e\n$stackTrace');
      return false;
    }
  }

  /// Adds a single order to the beginning of the saved orders history.
  Future<bool> addOrder(OrderModel newOrder) async {
    try {
      final currentOrders = getOrders();
      final updatedOrders = [newOrder, ...currentOrders];
      return await saveOrders(updatedOrders);
    } catch (e, stackTrace) {
      debugPrint('[AppLocalStorage] addOrder failed: $e\n$stackTrace');
      return false;
    }
  }

  /// Retrieves the list of saved orders. Returns an empty list if none exist or on error.
  List<OrderModel> getOrders() {
    try {
      final jsonString = _prefs.getString(_ordersKey);
      if (jsonString == null || jsonString.isEmpty) return [];

      final decoded = jsonDecode(jsonString) as List<dynamic>;
      return decoded
          .map((item) => OrderModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e, stackTrace) {
      debugPrint('[AppLocalStorage] getOrders failed: $e\n$stackTrace');
      return [];
    }
  }

  // ==================== Default Bluetooth Printer ====================

  /// Saves the MAC address and name of the last connected printer.
  Future<bool> saveLastPrinter({
    required String macAddress,
    required String name,
  }) async {
    try {
      final s1 = await _prefs.setString(_lastPrinterMacKey, macAddress);
      final s2 = await _prefs.setString(_lastPrinterNameKey, name);
      final success = s1 && s2;
      if (!success) {
        debugPrint(
          '[AppLocalStorage] saveLastPrinter incomplete - macSaved: $s1, nameSaved: $s2',
        );
      }
      return success;
    } catch (e, stackTrace) {
      debugPrint('[AppLocalStorage] saveLastPrinter failed: $e\n$stackTrace');
      return false;
    }
  }

  /// Gets the MAC address of the last connected printer, or null.
  String? getLastPrinterMac() {
    try {
      return _prefs.getString(_lastPrinterMacKey);
    } catch (e, stackTrace) {
      debugPrint('[AppLocalStorage] getLastPrinterMac failed: $e\n$stackTrace');
      return null;
    }
  }

  /// Gets the display name of the last connected printer, or null.
  String? getLastPrinterName() {
    try {
      return _prefs.getString(_lastPrinterNameKey);
    } catch (e, stackTrace) {
      debugPrint('[AppLocalStorage] getLastPrinterName failed: $e\n$stackTrace');
      return null;
    }
  }

  /// Clears stored printer data.
  Future<bool> clearLastPrinter() async {
    try {
      final r1 = await _prefs.remove(_lastPrinterMacKey);
      final r2 = await _prefs.remove(_lastPrinterNameKey);
      return r1 && r2;
    } catch (e, stackTrace) {
      debugPrint('[AppLocalStorage] clearLastPrinter failed: $e\n$stackTrace');
      return false;
    }
  }
}