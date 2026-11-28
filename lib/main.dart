import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens.dart';
import 'state.dart';
import 'widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await app.load();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: kBg,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarIconBrightness: Brightness.light));
  runApp(const CineApp());
}

class CineApp extends StatelessWidget {
  const CineApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => MaterialApp(
        title: 'CinePlus',
        debugShowCheckedModeBanner: false,
        locale: Locale(app.ar ? 'ar' : 'en'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: ThemeData(
          brightness: Brightness.dark,
          fontFamily: 'Cairo',
          scaffoldBackgroundColor: kBg,
          colorScheme: const ColorScheme.dark(primary: kYellow, surface: kCard),
          useMaterial3: true,
        ),
        home: Shell(key: ValueKey(app.ar)),
      ),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 2; // 0 movies, 1 series, 2 home, 3 search, 4 list

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const BrowseScreen(series: false),
      const BrowseScreen(series: true),
      HomeScreen(goTab: (i) => setState(() => _tab = i)),
      const SearchScreen(),
      const FavoritesScreen(),
    ];
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: _bar(),
    );
  }

  Widget _bar() {
    final items = <List<Object>>[
      [Icons.videocam_rounded, tr('الأفلام', 'Movies')],
      [Icons.video_library_rounded, tr('المسلسلات', 'Series')],
      [Icons.home_rounded, tr('الرئيسية', 'Home')],
      [Icons.search_rounded, tr('بحث', 'Search')],
      [Icons.bookmark_rounded, tr('القائمة', 'List')],
    ];
    return Container(
      decoration: BoxDecoration(
        color: kBg.withOpacity(0.97),
        border: const Border(top: BorderSide(color: Colors.white10)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: List.generate(items.length, (i) {
              final on = _tab == i;
              if (i == 2) {
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _tab = 2),
                    child: Center(
                      child: Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: kRed,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: on ? kYellow : Colors.white24, width: 2),
                        ),
                        child: const Icon(Icons.play_arrow_rounded,
                            size: 32, color: Colors.white),
                      ),
                    ),
                  ),
                );
              }
              return Expanded(
                child: InkWell(
                  onTap: () => setState(() => _tab = i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(items[i][0] as IconData,
                          color: on ? kYellow : Colors.white70),
                      const SizedBox(height: 2),
                      Text(items[i][1] as String,
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: on ? kYellow : Colors.white70)),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
