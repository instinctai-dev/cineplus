# CinePlus (سينما بلس)

Arabic-first (RTL) movies and series discovery app built with Flutter. Dark and yellow design, hero slider, genre chips, poster grids with filters, search, details with trailers and season/episode cards, and a saved list.

- Data and images: [TMDB](https://www.themoviedb.org/). This product uses the TMDB API but is not endorsed or certified by TMDB.
- No full-title streaming. Only official trailers open on YouTube. No scraping of any streaming or piracy site.
- Without a TMDB key the app shows fictional demo titles. Add a free key in Settings inside the app, or set the `TMDB_KEY` repo secret so CI bakes it into the APK.

## Build
GitHub Actions builds `CinePlus.apk` on every push to main (Actions tab and the `android-latest` release). Locally: `flutter create --platforms=android .` then `flutter run`.
