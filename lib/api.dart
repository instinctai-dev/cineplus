import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';
import 'state.dart';

const _base = 'https://api.themoviedb.org/3';
const _img = 'https://image.tmdb.org/t/p';

String? poster(String? p) => p == null ? null : '$_img/w500$p';
String? backdrop(String? p) => p == null ? null : '$_img/w780$p';
String? still(String? p) => p == null ? null : '$_img/w300$p';

class Api {
  static Future<Map<String, dynamic>> _get(
      String path, Map<String, String> q) async {
    final key = app.tmdbKey.trim();
    final params = <String, String>{
      'language': app.ar ? 'ar' : 'en-US',
      ...q,
    };
    final headers = <String, String>{};
    if (key.length > 60) {
      headers['Authorization'] = 'Bearer $key';
    } else {
      params['api_key'] = key;
    }
    final uri = Uri.parse('$_base$path').replace(queryParameters: params);
    final r = await http.get(uri, headers: headers).timeout(
          const Duration(seconds: 20),
        );
    if (r.statusCode != 200) {
      throw Exception('TMDB ${r.statusCode}');
    }
    return jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
  }

  static Media _parse(Map<String, dynamic> j, bool? series) {
    final mt = j['media_type'] as String?;
    final isSeries = series ?? (mt == 'tv');
    final date = (j['release_date'] ?? j['first_air_date'] ?? '') as String;
    return Media(
      id: (j['id'] as num).toInt(),
      name: (j['title'] ?? j['name'] ?? '') as String,
      overview: (j['overview'] ?? '') as String,
      poster: poster(j['poster_path'] as String?),
      backdrop: backdrop(j['backdrop_path'] as String?),
      year: date.length >= 4 ? date.substring(0, 4) : '',
      rating: ((j['vote_average'] ?? 0) as num).toDouble(),
      isSeries: isSeries,
      genres: ((j['genre_ids'] ?? <dynamic>[]) as List)
          .map((e) => (e as num).toInt())
          .toList(),
    );
  }

  static List<Media> _list(Map<String, dynamic> j, bool? series) {
    final res = (j['results'] ?? <dynamic>[]) as List;
    final out = <Media>[];
    for (final e in res) {
      final m = Map<String, dynamic>.from(e as Map);
      final mt = m['media_type'] as String?;
      if (series == null && mt != 'movie' && mt != 'tv') continue;
      out.add(_parse(m, series));
    }
    return out;
  }

  static Future<List<Media>> trending() async =>
      _list(await _get('/trending/all/week', {}), null);

  static Future<List<Media>> popular(bool series, {int page = 1}) async =>
      _list(await _get(series ? '/tv/popular' : '/movie/popular',
          {'page': '$page'}), series);

  static Future<List<Media>> topRated(bool series) async =>
      _list(await _get(series ? '/tv/top_rated' : '/movie/top_rated', {}),
          series);

  static Future<List<Media>> discover(bool series,
      {int page = 1, int? genre, String sort = 'popularity.desc'}) async {
    final q = <String, String>{'page': '$page', 'sort_by': sort};
    if (genre != null) q['with_genres'] = '$genre';
    if (sort.startsWith('vote_average')) q['vote_count.gte'] = '300';
    return _list(await _get(series ? '/discover/tv' : '/discover/movie', q),
        series);
  }

  static Future<List<Media>> search(String text) async =>
      _list(await _get('/search/multi', {'query': text}), null);

  static Future<Detail> detail(Media m) async {
    final kind = m.isSeries ? 'tv' : 'movie';
    final j = await _get('/$kind/${m.id}', {'append_to_response': 'videos,similar'});
    String? trailer;
    final vids = ((j['videos'] ?? {})['results'] ?? <dynamic>[]) as List;
    for (final v in vids) {
      final mv = Map<String, dynamic>.from(v as Map);
      if (mv['site'] == 'YouTube' && mv['type'] == 'Trailer') {
        trailer = mv['key'] as String?;
        break;
      }
    }
    if (trailer == null) {
      try {
        final en = await http.get(Uri.parse('$_base/$kind/${m.id}/videos').replace(
            queryParameters: {
              if (app.tmdbKey.length <= 60) 'api_key': app.tmdbKey.trim(),
            }),
            headers: {
              if (app.tmdbKey.length > 60)
                'Authorization': 'Bearer ${app.tmdbKey.trim()}'
            });
        if (en.statusCode == 200) {
          final ej = jsonDecode(en.body) as Map<String, dynamic>;
          for (final v in (ej['results'] ?? <dynamic>[]) as List) {
            final mv = Map<String, dynamic>.from(v as Map);
            if (mv['site'] == 'YouTube') {
              trailer = mv['key'] as String?;
              break;
            }
          }
        }
      } catch (_) {}
    }
    final genres = ((j['genres'] ?? <dynamic>[]) as List)
        .map((e) => ((e as Map)['name'] ?? '') as String)
        .toList();
    final rt = j['runtime'] ??
        ((j['episode_run_time'] is List && (j['episode_run_time'] as List).isNotEmpty)
            ? (j['episode_run_time'] as List).first
            : 0);
    final similar =
        _list(Map<String, dynamic>.from((j['similar'] ?? {}) as Map), m.isSeries);
    final full = _parse(j, m.isSeries);
    return Detail(
      title: Media(
        id: m.id,
        name: full.name.isEmpty ? m.name : full.name,
        overview: full.overview.isEmpty ? m.overview : full.overview,
        poster: full.poster ?? m.poster,
        backdrop: full.backdrop ?? m.backdrop,
        year: full.year.isEmpty ? m.year : full.year,
        rating: full.rating == 0 ? m.rating : full.rating,
        isSeries: m.isSeries,
        genres: m.genres,
      ),
      runtime: (rt as num?)?.toInt() ?? 0,
      seasons: ((j['number_of_seasons'] ?? 0) as num).toInt(),
      genreNames: genres,
      trailerKey: trailer,
      similar: similar,
    );
  }

  static Future<List<Episode>> episodes(int tvId, int season) async {
    final j = await _get('/tv/$tvId/season/$season', {});
    final out = <Episode>[];
    for (final e in (j['episodes'] ?? <dynamic>[]) as List) {
      final m = Map<String, dynamic>.from(e as Map);
      out.add(Episode(
        number: ((m['episode_number'] ?? 0) as num).toInt(),
        name: (m['name'] ?? '') as String,
        overview: (m['overview'] ?? '') as String,
        still: still(m['still_path'] as String?),
        runtime: ((m['runtime'] ?? 0) as num).toInt(),
      ));
    }
    return out;
  }
}
