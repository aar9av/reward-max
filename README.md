# Reward Max — Flutter UI

Minimalist, responsive dark-mode Flutter client for **Reward Max** (Web, Android, Windows) using **Riverpod**, **Firebase Google Authentication**, and **Dio**.

## Local Run (with Firebase Auth)
1. Copy/configure `dart_defines.local.json` (gitignored) and `android/app/google-services.json` (gitignored).
2. Run against `Backend_v1` (`http://localhost:5050`) or `Backend_v2` (`http://localhost:8080`):
   ```bash
   flutter pub get
   flutter run -d chrome --dart-define-from-file=dart_defines.local.json
   ```

## GitHub Pages Deployment
Pushing to `main` triggers `.github/workflows/deploy.yml`, which reads `API_BASE_URL` (Repository Variable) and `FIREBASE_*` (Repository Secrets) without committing keys to Git.
