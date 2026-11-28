import 'package:flutter/material.dart';
import 'models.dart';
import 'state.dart';
import 'screens_detail.dart';

const kBg = Color(0xFF0E1322);
const kCard = Color(0xFF171E33);
const kCard2 = Color(0xFF1F2842);
const kYellow = Color(0xFFF6C61A);
const kRed = Color(0xFFE5242F);
const kMuted = Color(0xFF9AA3BD);

LinearGradient _grad(int seed) {
  const pairs = <List<Color>>[
    [Color(0xFF3B1E54), Color(0xFF9B5DE5)],
    [Color(0xFF0B3C5D), Color(0xFF328CC1)],
    [Color(0xFF5C1A1B), Color(0xFFD1495B)],
    [Color(0xFF123524), Color(0xFF3E8E5A)],
    [Color(0xFF4A3000), Color(0xFFE0A030)],
    [Color(0xFF1B1B3A), Color(0xFF5C5CCF)],
  ];
  final p = pairs[seed.abs() % pairs.length];
  return LinearGradient(
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
      colors: [p[0], p[1]]);
}

class MediaImage extends StatelessWidget {
  final Media m;
  final bool wide;
  const MediaImage(this.m, {super.key, this.wide = false});

  @override
  Widget build(BuildContext context) {
    final url = wide ? (m.backdrop ?? m.poster) : (m.poster ?? m.backdrop);
    final fallback = Container(
      decoration: BoxDecoration(gradient: _grad(m.id)),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(10),
      child: Text(
        m.name,
        textAlign: TextAlign.center,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
      ),
    );
    if (url == null) return fallback;
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (c, e, s) => fallback,
      loadingBuilder: (c, child, prog) {
        if (prog == null) return child;
        return Container(color: kCard);
      },
    );
  }
}

class PosterCard extends StatelessWidget {
  final Media m;
  final double? width;
  const PosterCard(this.m, {super.key, this.width});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => DetailScreen(m))),
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white10),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    MediaImage(m),
                    PositionedDirectional(
                      top: 8,
                      start: 8,
                      child: _Badge(m.isSeries
                          ? tr('مسلسل', 'Series')
                          : tr('فيلم', 'Movie')),
                    ),
                    if (m.rating > 0)
                      PositionedDirectional(
                        bottom: 8,
                        end: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.65),
                              borderRadius: BorderRadius.circular(10)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(Icons.star_rounded,
                                size: 14, color: kYellow),
                            const SizedBox(width: 3),
                            Text(m.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w700)),
                          ]),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(m.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            if (m.year.isNotEmpty)
              Text(m.year,
                  style: const TextStyle(fontSize: 11, color: kMuted)),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  const _Badge(this.text);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(
            color: kRed, borderRadius: BorderRadius.circular(12)),
        child: Text(text,
            style: const TextStyle(
                fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
      );
}

class SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback? onMore;
  const SectionHeader(this.title,
      {super.key, this.icon = Icons.view_list_rounded, this.onMore});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
      child: Row(
        children: [
          Icon(icon, color: kYellow, size: 26),
          const SizedBox(width: 8),
          Expanded(
            child: Text(title,
                style: const TextStyle(
                    color: kYellow, fontSize: 17, fontWeight: FontWeight.w800)),
          ),
          if (onMore != null)
            GestureDetector(
              onTap: onMore,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                    color: kCard, borderRadius: BorderRadius.circular(20)),
                child: Text(tr('المزيد', 'More'),
                    style: const TextStyle(fontSize: 12, color: kMuted)),
              ),
            ),
        ],
      ),
    );
  }
}

class PosterRow extends StatelessWidget {
  final List<Media> items;
  const PosterRow(this.items, {super.key});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 235,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) => PosterCard(items[i], width: 125),
      ),
    );
  }
}

class PosterGrid extends StatelessWidget {
  final List<Media> items;
  final ScrollController? controller;
  final Widget? footer;
  const PosterGrid(this.items, {super.key, this.controller, this.footer});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: controller,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 12,
              crossAxisSpacing: 10,
              childAspectRatio: 0.52,
            ),
            delegate: SliverChildBuilderDelegate(
              (c, i) => PosterCard(items[i]),
              childCount: items.length,
            ),
          ),
        ),
        if (footer != null) SliverToBoxAdapter(child: footer),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }
}

class Loading extends StatelessWidget {
  const Loading({super.key});
  @override
  Widget build(BuildContext context) => const Center(
      child: Padding(
          padding: EdgeInsets.all(40),
          child: CircularProgressIndicator(color: kYellow)));
}

class ErrorBox extends StatelessWidget {
  final VoidCallback onRetry;
  const ErrorBox({super.key, required this.onRetry});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.wifi_off_rounded, size: 46, color: kMuted),
            const SizedBox(height: 10),
            Text(tr('تعذر التحميل. تأكد من الإنترنت ومفتاح TMDB.',
                'Could not load. Check your connection and TMDB key.'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: kMuted)),
            const SizedBox(height: 14),
            FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: kYellow, foregroundColor: Colors.black),
                onPressed: onRetry,
                child: Text(tr('إعادة المحاولة', 'Retry'))),
          ]),
        ),
      );
}
