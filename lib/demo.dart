import 'models.dart';

// Fictional demo titles shown until a TMDB key is added. No real posters.
List<Media> demoCatalog({required bool? series}) {
  final all = <Media>[];
  final names = <List<String>>[
    ['ظل الصحراء', 'Desert Shadow'],
    ['ليالي القاهرة', 'Cairo Nights'],
    ['الطريق الأخير', 'The Last Road'],
    ['نجمة الشمال', 'North Star'],
    ['حارة الأسرار', 'Alley of Secrets'],
    ['عودة الفارس', 'Return of the Knight'],
    ['بحر الغموض', 'Sea of Mystery'],
    ['سباق الزمن', 'Race Against Time'],
    ['قلوب متمردة', 'Rebel Hearts'],
    ['مدينة الضوء', 'City of Light'],
    ['وادي الذئاب', 'Wolf Valley'],
    ['حكاية نجم', 'A Star Story'],
    ['أبواب الليل', 'Doors of Night'],
    ['خط النار', 'Line of Fire'],
    ['رحلة المجهول', 'Journey Unknown'],
    ['آخر الغروب', 'Last Sunset'],
  ];
  final gen = [28, 18, 53, 878, 80, 12, 9648, 28, 10749, 878, 28, 18, 27, 28, 12, 18];
  final tvGen = [10759, 18, 80, 10765, 9648, 10759, 9648, 18, 18, 10765, 10759, 10751, 9648, 10759, 10765, 18];
  for (var i = 0; i < names.length; i++) {
    final isTv = i.isOdd;
    all.add(Media(
      id: 9000 + i,
      name: names[i][0],
      overview:
          'عنوان تجريبي. أضف مفتاح TMDB من الإعدادات لعرض الأفلام والمسلسلات الحقيقية مع الملصقات والتقييمات.\nDemo title. Add a TMDB key in Settings to see real movies and series.',
      poster: null,
      backdrop: null,
      year: '${2018 + (i % 8)}',
      rating: 6.2 + (i % 7) * 0.4,
      isSeries: isTv,
      genres: [isTv ? tvGen[i] : gen[i]],
    ));
  }
  if (series == null) return all;
  return all.where((m) => m.isSeries == series).toList();
}
