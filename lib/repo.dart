import 'api.dart';
import 'demo.dart';
import 'models.dart';
import 'state.dart';

class Repo {
  static Future<List<Media>> trending() async {
    if (!app.hasKey) return demoCatalog(series: null).take(6).toList();
    return Api.trending();
  }

  static Future<List<Media>> popular(bool series, {int page = 1}) async {
    if (!app.hasKey) return page > 1 ? <Media>[] : demoCatalog(series: series);
    return Api.popular(series, page: page);
  }

  static Future<List<Media>> topRated(bool series) async {
    if (!app.hasKey) {
      final l = demoCatalog(series: series);
      l.sort((a, b) => b.rating.compareTo(a.rating));
      return l;
    }
    return Api.topRated(series);
  }

  static Future<List<Media>> discover(bool series,
      {int page = 1, int? genre, String sort = 'popularity.desc'}) async {
    if (!app.hasKey) {
      if (page > 1) return <Media>[];
      var l = demoCatalog(series: series);
      if (genre != null) l = l.where((m) => m.genres.contains(genre)).toList();
      if (sort.startsWith('vote_average')) {
        l.sort((a, b) => b.rating.compareTo(a.rating));
      } else if (sort.contains('date')) {
        l.sort((a, b) => b.year.compareTo(a.year));
      }
      return l;
    }
    return Api.discover(series, page: page, genre: genre, sort: sort);
  }

  static Future<List<Media>> search(String q) async {
    if (!app.hasKey) {
      return demoCatalog(series: null)
          .where((m) => m.name.toLowerCase().contains(q.toLowerCase()))
          .toList();
    }
    return Api.search(q);
  }

  static Future<Detail> detail(Media m) async {
    if (!app.hasKey) {
      return Detail(
          title: m,
          runtime: m.isSeries ? 45 : 110,
          seasons: m.isSeries ? 2 : 0,
          genreNames: m.genres.map((g) => genreName(g, app.ar)).toList(),
          trailerKey: null,
          similar: demoCatalog(series: m.isSeries)
              .where((e) => e.id != m.id)
              .take(6)
              .toList());
    }
    return Api.detail(m);
  }

  static Future<List<Episode>> episodes(Media m, int season) async {
    if (!app.hasKey) {
      return List.generate(
          8,
          (i) => Episode(
              number: i + 1,
              name: '${tr('الحلقة', 'Episode')} ${i + 1}',
              overview: '',
              still: null,
              runtime: 45));
    }
    return Api.episodes(m.id, season);
  }
}
