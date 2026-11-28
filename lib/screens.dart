import 'dart:async';
import 'package:flutter/material.dart';
import 'models.dart';
import 'repo.dart';
import 'screens_detail.dart';
import 'state.dart';
import 'widgets.dart';

// ---------------- Home ----------------
class HomeScreen extends StatefulWidget {
  final void Function(int tab) goTab;
  const HomeScreen({super.key, required this.goTab});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Media>> _trend;
  late Future<List<Media>> _movies;
  late Future<List<Media>> _series;
  late Future<List<Media>> _top;
  final PageController _pc = PageController(viewportFraction: 1);
  int _page = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!_pc.hasClients) return;
      final n = _count;
      if (n < 2) return;
      _pc.animateToPage((_page + 1) % n,
          duration: const Duration(milliseconds: 450), curve: Curves.easeOut);
    });
  }

  int _count = 0;

  void _load() {
    _trend = Repo.trending();
    _movies = Repo.popular(false);
    _series = Repo.popular(true);
    _top = Repo.topRated(false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: kYellow,
      onRefresh: () async {
        setState(_load);
        await _trend;
      },
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          FutureBuilder<List<Media>>(
            future: _trend,
            builder: (c, s) {
              if (s.connectionState == ConnectionState.waiting) {
                return const SizedBox(height: 460, child: Loading());
              }
              if (s.hasError) {
                return SizedBox(
                    height: 300,
                    child: ErrorBox(onRetry: () => setState(_load)));
              }
              final items = (s.data ?? <Media>[]).take(6).toList();
              _count = items.length;
              return _hero(items);
            },
          ),
          const SizedBox(height: 4),
          _genreRow(),
          SectionHeader(tr('أفلام رائجة', 'Popular movies'),
              icon: Icons.movie_creation_rounded,
              onMore: () => widget.goTab(0)),
          _row(_movies),
          SectionHeader(tr('مسلسلات رائجة', 'Popular series'),
              icon: Icons.live_tv_rounded, onMore: () => widget.goTab(1)),
          _row(_series),
          SectionHeader(tr('الأعلى تقييماً', 'Top rated'),
              icon: Icons.star_rounded),
          _row(_top),
          const SizedBox(height: 110),
        ],
      ),
    );
  }

  Widget _row(Future<List<Media>> f) => FutureBuilder<List<Media>>(
        future: f,
        builder: (c, s) {
          if (s.connectionState == ConnectionState.waiting) {
            return const SizedBox(height: 235, child: Loading());
          }
          if (s.hasError) return const SizedBox(height: 40);
          return PosterRow(s.data ?? <Media>[]);
        },
      );

  Widget _hero(List<Media> items) {
    return SizedBox(
      height: 500,
      child: Stack(children: [
        PageView.builder(
          controller: _pc,
          itemCount: items.length,
          onPageChanged: (i) => setState(() => _page = i),
          itemBuilder: (c, i) => _heroPage(items[i]),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 8,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(items.length, (i) {
              final on = i == _page;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: on ? 26 : 8,
                height: 8,
                decoration: BoxDecoration(
                    color: on ? kYellow : Colors.white30,
                    borderRadius: BorderRadius.circular(8)),
              );
            }),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(children: [
              const _Logo(),
              const SizedBox(width: 8),
              const Text('CinePlus',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              const Spacer(),
              _round(Icons.settings_rounded, () => showSettings(context)),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _round(IconData i, VoidCallback f) => InkWell(
        onTap: f,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.all(9),
          decoration: const BoxDecoration(
              color: Colors.black45, shape: BoxShape.circle),
          child: Icon(i, size: 22),
        ),
      );

  Widget _heroPage(Media m) {
    return GestureDetector(
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => DetailScreen(m))),
      child: Stack(fit: StackFit.expand, children: [
        MediaImage(m, wide: true),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.black38, Colors.transparent, kBg],
              stops: [0, 0.4, 1],
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 40,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(m.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 28, fontWeight: FontWeight.w900, height: 1.2)),
            const SizedBox(height: 8),
            Text(
                [
                  m.isSeries ? tr('مسلسل', 'Series') : tr('فيلم', 'Movie'),
                  if (m.genres.isNotEmpty) genreName(m.genres.first, app.ar),
                  if (m.year.isNotEmpty) m.year,
                ].where((e) => e.isNotEmpty).join('  •  '),
                style: const TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              InkWell(
                onTap: () => app.toggleFav(m),
                borderRadius: BorderRadius.circular(40),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: Colors.white12,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white24)),
                  child: Icon(
                      app.isFav(m) ? Icons.check_rounded : Icons.add_rounded),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: kYellow,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 34, vertical: 15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30))),
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => DetailScreen(m))),
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(tr('التفاصيل', 'Details'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w900, fontSize: 16)),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _genreRow() {
    final all = <Genre>[...movieGenres];
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
        itemCount: all.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (c, i) {
          final g = all[i];
          return GestureDetector(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => Scaffold(
                    backgroundColor: kBg,
                    appBar: AppBar(
                        backgroundColor: kBg,
                        title: Text(app.ar ? g.ar : g.en)),
                    body: BrowseScreen(series: false, initialGenre: g.id)))),
            child: Column(children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                      colors: [kCard2, kCard],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                  border: Border.all(color: kYellow.withOpacity(0.7), width: 1.5),
                ),
                child: Icon(_icon(g.id), color: kYellow),
              ),
              const SizedBox(height: 6),
              Text(app.ar ? g.ar : g.en,
                  style: const TextStyle(fontSize: 11, color: kMuted)),
            ]),
          );
        },
      ),
    );
  }

  IconData _icon(int id) {
    switch (id) {
      case 28:
        return Icons.local_fire_department_rounded;
      case 12:
        return Icons.explore_rounded;
      case 16:
        return Icons.animation_rounded;
      case 35:
        return Icons.sentiment_very_satisfied_rounded;
      case 80:
        return Icons.gavel_rounded;
      case 18:
        return Icons.theater_comedy_rounded;
      case 14:
        return Icons.auto_awesome_rounded;
      case 27:
        return Icons.nightlight_round;
      case 10749:
        return Icons.favorite_rounded;
      case 878:
        return Icons.rocket_launch_rounded;
      default:
        return Icons.bolt_rounded;
    }
  }
}

class _Logo extends StatelessWidget {
  const _Logo();
  @override
  Widget build(BuildContext context) => Container(
        width: 34,
        height: 34,
        decoration: const BoxDecoration(color: kRed, shape: BoxShape.circle),
        child: const Icon(Icons.play_arrow_rounded, color: Colors.white),
      );
}

// ---------------- Browse ----------------
class BrowseScreen extends StatefulWidget {
  final bool series;
  final int? initialGenre;
  const BrowseScreen({super.key, required this.series, this.initialGenre});
  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  final List<Media> _items = [];
  final ScrollController _sc = ScrollController();
  int _page = 1;
  bool _loading = false;
  bool _error = false;
  bool _end = false;
  int? _genre;
  String _sort = 'popularity.desc';

  @override
  void initState() {
    super.initState();
    _genre = widget.initialGenre;
    _sc.addListener(() {
      if (_sc.position.pixels > _sc.position.maxScrollExtent - 400) _more();
    });
    _more();
  }

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  Future<void> _more() async {
    if (_loading || _end) return;
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      final r = await Repo.discover(widget.series,
          page: _page, genre: _genre, sort: _sort);
      if (!mounted) return;
      setState(() {
        if (r.isEmpty) {
          _end = true;
        } else {
          _items.addAll(r);
          _page++;
        }
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = true;
      });
    }
  }

  void _reset() {
    setState(() {
      _items.clear();
      _page = 1;
      _end = false;
    });
    _more();
  }

  @override
  Widget build(BuildContext context) {
    final genres = widget.series ? tvGenres : movieGenres;
    final sorts = <List<String>>[
      ['popularity.desc', tr('الأشهر', 'Popular')],
      ['vote_average.desc', tr('الأعلى تقييماً', 'Top rated')],
      [
        widget.series ? 'first_air_date.desc' : 'primary_release_date.desc',
        tr('الأحدث', 'Newest')
      ],
    ];
    return SafeArea(
      bottom: false,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
                widget.initialGenre != null
                    ? ''
                    : (widget.series
                        ? tr('المسلسلات', 'Series')
                        : tr('الأفلام', 'Movies')),
                style: const TextStyle(
                    color: kYellow, fontSize: 22, fontWeight: FontWeight.w900)),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            children: [
              for (final s in sorts)
                _pill(s[1], _sort == s[0], () {
                  _sort = s[0];
                  _reset();
                }),
              Container(
                  width: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  color: Colors.white24),
              _pill(tr('الكل', 'All'), _genre == null, () {
                _genre = null;
                _reset();
              }),
              for (final g in genres)
                _pill(app.ar ? g.ar : g.en, _genre == g.id, () {
                  _genre = g.id;
                  _reset();
                }),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _items.isEmpty
              ? (_loading
                  ? const Loading()
                  : _error
                      ? ErrorBox(onRetry: _more)
                      : Center(
                          child: Text(tr('لا توجد نتائج', 'No results'),
                              style: const TextStyle(color: kMuted))))
              : PosterGrid(_items,
                  controller: _sc,
                  footer: _loading
                      ? const Loading()
                      : (_error ? ErrorBox(onRetry: _more) : null)),
        ),
      ]),
    );
  }

  Widget _pill(String t, bool on, VoidCallback f) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: GestureDetector(
          onTap: f,
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
                color: on ? kYellow : kCard,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: on ? kYellow : Colors.white10)),
            child: Text(t,
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: on ? Colors.black : Colors.white)),
          ),
        ),
      );
}

// ---------------- Search ----------------
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _c = TextEditingController();
  Timer? _deb;
  List<Media> _res = [];
  bool _loading = false;
  bool _error = false;
  String _last = '';

  @override
  void dispose() {
    _deb?.cancel();
    _c.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    _deb?.cancel();
    _deb = Timer(const Duration(milliseconds: 450), () => _run(v.trim()));
  }

  Future<void> _run(String q) async {
    if (q.isEmpty) {
      setState(() {
        _res = [];
        _last = '';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = false;
      _last = q;
    });
    try {
      final r = await Repo.search(q);
      if (!mounted || _last != q) return;
      setState(() {
        _res = r;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
          child: TextField(
            controller: _c,
            onChanged: _onChanged,
            textInputAction: TextInputAction.search,
            onSubmitted: (v) => _run(v.trim()),
            decoration: InputDecoration(
              hintText: tr('ابحث عن فيلم أو مسلسل...', 'Search movies or series...'),
              hintStyle: const TextStyle(color: kMuted),
              prefixIcon: const Icon(Icons.search_rounded, color: kMuted),
              filled: true,
              fillColor: kCard,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none),
            ),
          ),
        ),
        Expanded(
          child: _loading
              ? const Loading()
              : _error
                  ? ErrorBox(onRetry: () => _run(_last))
                  : _res.isEmpty
                      ? Center(
                          child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                              const Icon(Icons.movie_filter_rounded,
                                  size: 56, color: kCard2),
                              const SizedBox(height: 8),
                              Text(
                                  _last.isEmpty
                                      ? tr('ابدأ بالكتابة للبحث', 'Type to search')
                                      : tr('لا توجد نتائج', 'No results'),
                                  style: const TextStyle(color: kMuted)),
                            ]))
                      : PosterGrid(_res),
        ),
      ]),
    );
  }
}

// ---------------- My list ----------------
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Text(tr('قائمتي', 'My list'),
              style: const TextStyle(
                  color: kYellow, fontSize: 22, fontWeight: FontWeight.w900)),
        ),
        Expanded(
          child: app.favorites.isEmpty
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.bookmark_border_rounded,
                      size: 56, color: kCard2),
                  const SizedBox(height: 8),
                  Text(tr('قائمتك فاضية. اضغط + على أي عمل', 'Your list is empty. Tap + on any title.'),
                      style: const TextStyle(color: kMuted)),
                ]))
              : PosterGrid(app.favorites),
        ),
      ]),
    );
  }
}

// ---------------- Settings ----------------
void showSettings(BuildContext context) {
  final c = TextEditingController(text: app.tmdbKey);
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: kCard,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr('الإعدادات', 'Settings'),
              style: const TextStyle(
                  color: kYellow, fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 14),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeColor: kYellow,
            title: Text(tr('اللغة العربية', 'Arabic language')),
            value: app.ar,
            onChanged: (v) {
              app.setAr(v);
              Navigator.of(ctx).pop();
            },
          ),
          const SizedBox(height: 6),
          Text(tr('مفتاح TMDB (مجاني)', 'TMDB API key (free)'),
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          TextField(
            controller: c,
            decoration: InputDecoration(
              hintText: 'API key / Read Access Token',
              filled: true,
              fillColor: kCard2,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 6),
          Text(
              tr('سجّل في themoviedb.org وخد المفتاح من Settings > API. من غيره التطبيق بيعرض بيانات تجريبية.',
                  'Sign up at themoviedb.org and copy the key from Settings > API. Without it the app shows demo data.'),
              style: const TextStyle(color: kMuted, fontSize: 12, height: 1.5)),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: kYellow,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14)),
              onPressed: () {
                app.setKey(c.text);
                Navigator.of(ctx).pop();
              },
              child: Text(tr('حفظ', 'Save'),
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
          const SizedBox(height: 10),
          Text(
              tr('البيانات والصور من TMDB. التطبيق لا يشغّل أفلام كاملة، فقط الإعلانات الرسمية.',
                  'Data and images by TMDB. The app does not stream full titles, only official trailers.'),
              style: const TextStyle(color: kMuted, fontSize: 11)),
        ],
      ),
    ),
  );
}
