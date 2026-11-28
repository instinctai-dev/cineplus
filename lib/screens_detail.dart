import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'models.dart';
import 'repo.dart';
import 'state.dart';
import 'widgets.dart';

class DetailScreen extends StatefulWidget {
  final Media media;
  const DetailScreen(this.media, {super.key});
  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Future<Detail> _f;
  int _season = 1;
  Future<List<Episode>>? _eps;

  @override
  void initState() {
    super.initState();
    _f = Repo.detail(widget.media);
    app.addListener(_changed);
  }

  @override
  void dispose() {
    app.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _trailer(String key) async {
    final uri = Uri.parse('https://www.youtube.com/watch?v=$key');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.media;
    return Scaffold(
      backgroundColor: kBg,
      body: FutureBuilder<Detail>(
        future: _f,
        builder: (context, snap) {
          final d = snap.data;
          final t = d?.title ?? m;
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: kBg,
                pinned: true,
                expandedHeight: 320,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: CircleAvatar(
                    backgroundColor: Colors.black54,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_rounded,
                          color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(fit: StackFit.expand, children: [
                    MediaImage(t, wide: true),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, kBg],
                          stops: [0.45, 1],
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.name,
                          style: const TextStyle(
                              fontSize: 24, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 10),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        _chip(t.isSeries
                            ? tr('مسلسل', 'Series')
                            : tr('فيلم', 'Movie')),
                        if (t.year.isNotEmpty) _chip(t.year),
                        if (t.rating > 0)
                          _chip('★ ${t.rating.toStringAsFixed(1)}',
                              color: kYellow, text: Colors.black),
                        if (d != null && d.runtime > 0)
                          _chip('${d.runtime} ${tr('د', 'min')}'),
                        if (d != null && d.seasons > 0)
                          _chip('${d.seasons} ${tr('مواسم', 'seasons')}'),
                      ]),
                      if (d != null && d.genreNames.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(d.genreNames.join(' • '),
                            style: const TextStyle(color: kMuted)),
                      ],
                      const SizedBox(height: 18),
                      Row(children: [
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                                backgroundColor: kYellow,
                                foregroundColor: Colors.black,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16))),
                            onPressed: (d?.trailerKey == null)
                                ? null
                                : () => _trailer(d!.trailerKey!),
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: Text(tr('شاهد الإعلان', 'Watch trailer'),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        InkWell(
                          onTap: () => app.toggleFav(t),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                                color: kCard2,
                                borderRadius: BorderRadius.circular(16)),
                            child: Icon(
                                app.isFav(t)
                                    ? Icons.check_rounded
                                    : Icons.add_rounded,
                                color: app.isFav(t) ? kYellow : Colors.white),
                          ),
                        ),
                      ]),
                      if (snap.connectionState == ConnectionState.waiting)
                        const Loading(),
                      if (snap.hasError)
                        ErrorBox(
                            onRetry: () => setState(() {
                                  _f = Repo.detail(m);
                                })),
                      const SizedBox(height: 18),
                      if (t.overview.isNotEmpty) ...[
                        Text(tr('القصة', 'Story'),
                            style: const TextStyle(
                                color: kYellow,
                                fontSize: 17,
                                fontWeight: FontWeight.w800)),
                        const SizedBox(height: 6),
                        Text(t.overview,
                            style: const TextStyle(height: 1.7, color: Colors.white70)),
                      ],
                    ],
                  ),
                ),
              ),
              if (d != null && t.isSeries && d.seasons > 0)
                SliverToBoxAdapter(child: _episodes(t, d.seasons)),
              if (d != null && d.similar.isNotEmpty)
                SliverToBoxAdapter(
                  child: Column(children: [
                    SectionHeader(tr('أعمال مشابهة', 'Similar')),
                    PosterRow(d.similar),
                  ]),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          );
        },
      ),
    );
  }

  Widget _chip(String s, {Color color = kCard2, Color text = Colors.white}) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration:
            BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
        child: Text(s,
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w700, color: text)),
      );

  Widget _episodes(Media t, int seasons) {
    _eps ??= Repo.episodes(t, _season);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(tr('الحلقات', 'Episodes'), icon: Icons.video_library_rounded),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: seasons,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final sel = _season == i + 1;
              return ChoiceChip(
                label: Text('${tr('الموسم', 'Season')} ${i + 1}'),
                selected: sel,
                selectedColor: kYellow,
                backgroundColor: kCard,
                labelStyle: TextStyle(
                    color: sel ? Colors.black : Colors.white,
                    fontWeight: FontWeight.w700),
                onSelected: (_) => setState(() {
                  _season = i + 1;
                  _eps = Repo.episodes(t, _season);
                }),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<Episode>>(
          future: _eps,
          builder: (c, s) {
            if (s.connectionState == ConnectionState.waiting) {
              return const Loading();
            }
            final eps = s.data ?? <Episode>[];
            return Column(
              children: eps.map((e) => _epCard(t, e)).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _epCard(Media t, Episode e) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
          color: kCard, borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Row(children: [
        SizedBox(
          width: 130,
          height: 80,
          child: Stack(fit: StackFit.expand, children: [
            e.still != null
                ? Image.network(e.still!,
                    fit: BoxFit.cover,
                    errorBuilder: (c, x, y) => MediaImage(t, wide: true))
                : MediaImage(t, wide: true),
            Container(color: Colors.black26),
            Center(
              child: Text('${e.number}',
                  style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: kYellow)),
            ),
          ]),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(
                    e.overview.isEmpty
                        ? (e.runtime > 0 ? '${e.runtime} ${tr('د', 'min')}' : '')
                        : e.overview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: kMuted)),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}
