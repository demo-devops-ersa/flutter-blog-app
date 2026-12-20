# Flutter Blog App (`flutter-blog-app`)

Aplikasi mobile **Flutter** untuk demo Blog yang terhubung ke `golang-blog-api`.

## Local Development (Docker Compose)

Menjalankan preview Flutter Web + test via Docker Compose:

```bash
cp .env.example .env
docker compose up --build
```

Atau menjalankan unit/widget test via container:

```bash
docker compose run --rm flutter flutter test
```

## CI/CD (GitHub Actions)

Saat push ke branch `development`, `testing`, `staging`, atau `master`:
1. `test`: Menjalankan `flutter analyze` dan `flutter test`.
2. `build-android`: Build release APK (`app-release.apk`) sesuai environment (`API_BASE_URL` dari GitHub Environment variable).
3. `build-ios`: Build iOS di `macos-latest` (`--no-codesign`) dan membungkus `flutter-blog-app-unsigned.ipa`.
4. `release`: Membuat Git Tag & GitHub Release dengan file `.apk` & `.ipa` terlampir, menggunakan tag terpisah per environment (`vYYYY.MM.DD-<short-sha>-<branch>` sebagai prerelease untuk non-`master`, dan `vYYYY.MM.DD-<short-sha>` untuk `master`).
