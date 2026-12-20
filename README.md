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

Workflow dipisah per environment di `.github/workflows/` dan berjalan otomatis saat `push` (langsung build Android & iOS dengan `API_BASE_URL` dari GitHub Environment variable, serta `cancel-in-progress: true`):

| Branch | Environment | Workflow | Output | GitHub Release |
| :--- | :--- | :--- | :--- | :--- |
| `development` | `development` | `.github/workflows/development.yaml` | Artifact `android-apk-development` & `ios-ipa-development` | - |
| `testing` | `testing` | `.github/workflows/testing.yaml` | Artifact `android-apk-testing` & `ios-ipa-testing` | - |
| `staging` | `staging` | `.github/workflows/staging.yaml` | Artifact `android-apk-staging` & `ios-ipa-staging` | - |
| `master` | `production` | `.github/workflows/production.yaml` | Artifact `android-apk` & `ios-ipa` | `production-<ddmmyy>-<shortsha>` (`.apk` & `.ipa` terlampir) |
