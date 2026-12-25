# CVMatch

CVMatch is a Flutter client backed by a FastAPI service and PostgreSQL with
pgvector. The Flutter app lives in `frontend/`; the API and database setup live
in `ai-service/`.

## Requirements

- Flutter SDK compatible with the version in `frontend/pubspec.yaml`
- Python 3.10 or newer
- Docker Desktop (for PostgreSQL)
- Ollama with the model configured in `ai-service/.env` (needed for matching)

## Start the backend

From the repository root, create the local environment file and start the
database:

```powershell
if (-not (Test-Path ai-service/.env)) {
    Copy-Item ai-service/.env.example ai-service/.env
}
Set-Location ai-service
docker compose up -d --wait
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
python -m spacy download fr_core_news_sm
uvicorn main:app --env-file .env --reload --port 8000
```

The API health check is available at `http://127.0.0.1:8000/health`.
The development database defaults to port `5433` and database `projetmobile`.
Keep the default password for local development only; use a strong password and
private network settings for a deployed database.

## Start the Flutter app

In another terminal, from the repository root:

```powershell
Set-Location frontend
flutter pub get
flutter run
```

Android emulators use `10.0.2.2` by default to reach the host API. For a
physical Android device connected by USB, forward the port with
`adb reverse tcp:8000 tcp:8000`. Then start the app normally.

If you want to explicitly set the emulator URL, run:

```powershell
flutter run --dart-define=API_URL=http://10.0.2.2:8000
```

For a physical device on the same network, start the API with
`uvicorn main:app --env-file .env --host 0.0.0.0 --port 8000` and pass the
computer's LAN address, for example (development builds only; Android release
builds require HTTPS):

```powershell
flutter run --dart-define=API_URL=http://192.168.1.20:8000
```

Replace the example address with the computer's actual LAN address. Flutter Web
can use `flutter run -d chrome --web-port 5000`; configure `CORS_ORIGINS` in
`ai-service/.env` to include the origin used by the browser.

## Configuration

Copy `ai-service/.env.example` to `ai-service/.env` and set values for your
environment. `DATABASE_URL` must match the PostgreSQL password and host port;
`OLLAMA_URL` and `OLLAMA_MODEL` configure local model access. `CORS_ORIGINS` is
a comma-separated list of browser origins allowed to call the API.

Do not commit `.env`, database credentials, signing keys, or production API
secrets.

For an Android release, create a signing key and a local
`frontend/android/key.properties` with `storeFile`, `storePassword`, `keyAlias`,
and `keyPassword`. The file is ignored by Git. A release build without this
file is unsigned and must be signed before distribution. Set a bundle identifier
you control before publishing; `com.cvmatch.mobile` is the current project
identifier and may need to change if it is already registered.

Build a signed Android app bundle with your HTTPS API endpoint:

```powershell
Set-Location frontend
flutter build appbundle --release --dart-define=API_URL=https://api.example.com
```
