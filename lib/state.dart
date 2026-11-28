import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

const String kBuildTmdbKey = String.fromEnvironment('TMDB_KEY');

class AppState extends ChangeNotifier {
  bool ar = true;
  String tmdbKey = kBuildTmdbKey;
  List<Media> favorites = [];
  late SharedPreferences _p;

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    ar = _p.getBool('ar') ?? true;
    final k = _p.getString('tmdb_key') ?? '';
    if (k.isNotEmpty) tmdbKey = k;
    final f = _p.getString('favs');
    if (f != null) {
      try {
        favorites = Media.decodeList(f);
      } catch (_) {
        favorites = [];
      }
    }
  }

  bool get hasKey => tmdbKey.trim().isNotEmpty;

  void setAr(bool v) {
    ar = v;
    _p.setBool('ar', v);
    notifyListeners();
  }

  void setKey(String k) {
    tmdbKey = k.trim();
    _p.setString('tmdb_key', tmdbKey);
    notifyListeners();
  }

  bool isFav(Media m) => favorites.any((e) => e.key == m.key);

  void toggleFav(Media m) {
    if (isFav(m)) {
      favorites.removeWhere((e) => e.key == m.key);
    } else {
      favorites.insert(0, m);
    }
    _p.setString('favs', Media.encodeList(favorites));
    notifyListeners();
  }
}

final AppState app = AppState();

String tr(String ar, String en) => app.ar ? ar : en;
