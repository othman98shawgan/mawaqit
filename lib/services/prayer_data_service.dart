import 'dart:convert';

import 'package:alfajr/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/prayer_times.dart';
import '../models/custom_prayer_place.dart';
import 'locale_service.dart';

/// Manages user-imported custom prayer places and provides the active 366-day prayer list.
class PrayerDataNotifier extends ChangeNotifier {
  static const String _indexKey = 'custom_places_index';
  static const String _placePrefix = 'custom_place_';
  static const String customIdPrefix = 'custom_';

  /// Active cache for non-widget callers (e.g. background alarm scheduling).
  static List<dynamic> activePrayerList = cachedPrayersList;
  static bool activeApplyDst = true;

  final List<CustomPrayerPlace> _places = [];

  List<CustomPrayerPlace> get places => List.unmodifiable(_places);

  /// Loads all saved custom places synchronously from an initialized [SharedPreferences].
  void loadFromPrefs(SharedPreferences prefs) {
    _places.clear();
    final rawIndex = prefs.getString(_indexKey);
    if (rawIndex == null || rawIndex.isEmpty) return;

    try {
      final ids = (json.decode(rawIndex) as List<dynamic>).cast<String>();
      for (final id in ids) {
        final rawPlace = prefs.getString('$_placePrefix$id');
        if (rawPlace == null || rawPlace.isEmpty) continue;
        final decoded = json.decode(rawPlace) as Map<String, dynamic>;
        _places.add(CustomPrayerPlace.fromJson(decoded));
      }
    } catch (e) {
      debugPrint('Error loading custom prayer places: $e');
    }
  }

  /// Reloads all saved custom places asynchronously.
  Future<void> reload() async {
    final prefs = await SharedPreferences.getInstance();
    loadFromPrefs(prefs);
    notifyListeners();
  }

  bool isCustomCity(String cityKey) => cityKey.startsWith(customIdPrefix);

  CustomPrayerPlace? getPlaceById(String id) {
    for (final place in _places) {
      if (place.id == id) return place;
    }
    return null;
  }

  List<dynamic> getPrayerListForCity(String cityKey) {
    if (isCustomCity(cityKey)) {
      final place = getPlaceById(cityKey);
      if (place != null && place.prayers.isNotEmpty) {
        return place.prayers;
      }
    }
    return cachedPrayersList;
  }

  /// Returns whether the app's DST shift should be applied for [cityKey].
  /// Built-in cities use winter-time data and always apply app DST.
  /// Custom places apply app DST only if the imported table does NOT already include DST.
  bool shouldApplyDstForCity(String cityKey) {
    if (isCustomCity(cityKey)) {
      final place = getPlaceById(cityKey);
      if (place != null) {
        return !place.includesDst;
      }
    }
    return true;
  }

  /// Resolves the display name for a built-in city key or custom place ID.
  String resolveCityName(String cityKey, AppLocalizations l10n) {
    if (isCustomCity(cityKey)) {
      final place = getPlaceById(cityKey);
      if (place != null) return place.name;
      return l10n.alQuds;
    }
    return getCitiesMap(l10n)[cityKey] ?? cityKey;
  }

  /// Updates the static active cache used by non-widget services.
  void syncActiveCity(String cityKey) {
    activePrayerList = getPrayerListForCity(cityKey);
    activeApplyDst = shouldApplyDstForCity(cityKey);
  }

  Future<void> addPlace(CustomPrayerPlace place) async {
    _places.add(place);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_placePrefix${place.id}', json.encode(place.toJson()));
    await _saveIndex(prefs);
    notifyListeners();
  }

  Future<void> updatePlace(CustomPrayerPlace place) async {
    final idx = _places.indexWhere((p) => p.id == place.id);
    if (idx < 0) return;
    _places[idx] = place;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_placePrefix${place.id}', json.encode(place.toJson()));
    notifyListeners();
  }

  Future<void> deletePlace(String id) async {
    _places.removeWhere((p) => p.id == id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_placePrefix$id');
    await _saveIndex(prefs);
    notifyListeners();
  }

  Future<void> _saveIndex(SharedPreferences prefs) async {
    final ids = _places.map((p) => p.id).toList(growable: false);
    await prefs.setString(_indexKey, json.encode(ids));
  }
}
