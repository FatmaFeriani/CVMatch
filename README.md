# CVMatch

CVMatch is a Flutter client backed by a FastAPI service and PostgreSQL with
pgvector. The Flutter app lives in `frontend/`; the API and database setup live
in `ai-service/`.

## Requirements

- Flutter SDK compatible with the version in `frontend/pubspec.yaml`
- Python 3.10 or newer
- Docker Desktop (for PostgreSQL)
- Ollama with the model set in `ai-service/.env` (needed for matching)

## 1. Start the backend

Open Docker Desktop, then run these commands in PowerShell from the repository root.

First time only:

```powershell
cd ai-service
Copy-Item .env.example .env
docker compose up -d --wait
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
python -m spacy download fr_core_news_sm
ollama pull mistral
uvicorn main:app --env-file .env --reload --port 8000
```

Every time after that:

```powershell
cd ai-service
docker compose up -d --wait
.\.venv\Scripts\Activate.ps1
uvicorn main:app --env-file .env --reload --port 8000
```

Check that <http://127.0.0.1:8000/health> returns `"status":"ok"`.
Keep this terminal open.

## 2. Start the Flutter app

Open a second terminal at the repository root.

### Physical Android phone (USB)

Enable USB debugging on the phone, plug it in and accept the
"Allow USB debugging?" prompt.

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" reverse tcp:8000 tcp:8000
cd frontend
flutter run --dart-define=API_URL=http://127.0.0.1:8000
```

The `--dart-define` option is required: without it, the app uses the emulator
address and cannot reach the server. Run the `adb reverse` command again after
unplugging or restarting the phone.

### Android emulator

```powershell
cd frontend
flutter run
```

The app uses `http://10.0.2.2:8000` by default.

### Web

```powershell
cd frontend
flutter run -d chrome --web-port 5000
```

If you use another port, add its origin to `CORS_ORIGINS` in `ai-service/.env`.

## Troubleshooting

| Problem | Fix |
| --- | --- |
| "Cannot reach the server" | Check `/health`, run `adb reverse` again and pass `API_URL` |
| `device unauthorized` | Unlock the phone, replug it and accept the prompt |
| `adb.exe` not found | Run `flutter doctor -v` to find the Android SDK folder |
| Scripts are disabled in PowerShell | Run `Set-ExecutionPolicy -Scope Process Bypass` |
| Database timeout at startup | Start Docker Desktop and check `docker compose ps` |

## Configuration

`ai-service/.env` holds the settings. `DATABASE_URL` must match the PostgreSQL
password and port (default `5433`, database `projetmobile`). `OLLAMA_URL` and
`OLLAMA_MODEL` configure the local model, and `CORS_ORIGINS` lists the allowed
browser origins.

Do not commit `.env`, database credentials, signing keys or API secrets. The
default database password is for local development only.

## Android release build

Create a signing key and `frontend/android/key.properties` with `storeFile`,
`storePassword`, `keyAlias` and `keyPassword`. Release builds require an HTTPS
API endpoint:

```powershell
cd frontend
flutter build appbundle --release --dart-define=API_URL=https://api.example.com
```