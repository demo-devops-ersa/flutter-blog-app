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

Workflow dipisah per environment (`cicd-{env}.yaml`) dan per scope kualitas/keamanan (`scan-{scope}.yaml`) di `.github/workflows/`. Keempat scan (`scan-sonarqube.yaml`, `scan-secret.yaml`, `scan-dependency.yaml`, `scan-iac.yaml`) berjalan paralel pada Pull Request (`scan-pr.yaml`), lalu digabung menjadi satu laporan terpadu oleh `scan-report.yaml`. Workflow `cicd-{env}.yaml` pada `push` langsung menjalankan build/release tanpa mengulang scan (gunakan branch protection wajib PR + status check scan di GitHub):

| Branch | Environment | Workflow | Output | GitHub Release |
| :--- | :--- | :--- | :--- | :--- |
| `development` | `development` | `.github/workflows/cicd-development.yaml` | Artifact `android-apk-development` & `ios-ipa-development` | - |
| `testing` | `testing` | `.github/workflows/cicd-testing.yaml` | Artifact `android-apk-testing` & `ios-ipa-testing` | - |
| `staging` | `staging` | `.github/workflows/cicd-staging.yaml` | Artifact `android-apk-staging` & `ios-ipa-staging` | - |
| `master` | `production` | `.github/workflows/cicd-production.yaml` | Artifact `android-apk` & `ios-ipa` | `production-<ddmmyy>-<shortsha>` (`.apk` & `.ipa` terlampir) |

