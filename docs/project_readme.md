# 67 music player

67 music player is a Flutter desktop MP3 player backed by a Flask API. It supports role-based accounts, private listener libraries, public artist uploads, a discovery feed, playback controls, upload validation, and track deletion.

This README is written like a project presentation and technical walkthrough. It explains what the app does, how the system is built, how data moves through it, and how to run or demonstrate it.

## Presentation Overview

### Slide 1: Project Idea

67 music player is a desktop music app where users can create accounts, upload MP3 files, listen to tracks, and discover public songs uploaded by artists.

The project combines:

- A Flutter desktop frontend for the user interface and playback experience.
- A Flask backend for authentication, upload handling, track metadata, and file serving.
- A local SQLite database for user and track records.
- A local uploads folder for the actual MP3 files.

### Slide 2: Main Problem Solved

The app gives two types of users different music workflows:

| User Type | Main Goal | What They Can Do |
| --- | --- | --- |
| Listener | Keep a private MP3 library | Register, activate account, upload private MP3s, play private tracks, browse Discovery |
| Artist | Publish music publicly | Register, activate account, upload public tracks with title and genre, browse Discovery |

### Slide 3: Key Features

- Account registration with role selection.
- Login with local account activation.
- Simulated email activation for demo use.
- Simulated password reset request.
- Private listener uploads.
- Public artist uploads.
- Discovery feed for public music.
- MP3 playback from local files or backend-hosted tracks.
- Waveform-style animated player art.
- Play, pause, seek, duration, mute, and volume controls.
- Track deletion with confirmation.
- Upload validation for file type, size, title, genre, and role.

## System Architecture

### High-Level Architecture

```text
+------------------------------+
|      Flutter Desktop App      |
|  screens, widgets, providers  |
+--------------+---------------+
               |
               | HTTP JSON + multipart upload
               v
+------------------------------+
|          Flask API            |
| auth, validation, track API   |
+--------------+---------------+
               |
        +------+--------+
        |               |
        v               v
+--------------+  +----------------+
| SQLite DB    |  | uploads folder |
| users/tracks |  | MP3 files      |
+--------------+  +----------------+
```

The frontend never talks directly to the database or file system. It only communicates with the Flask backend through HTTP requests. The backend owns persistence, validation, and file serving.

### Runtime Components

| Layer | Main Files | Responsibility |
| --- | --- | --- |
| App shell | `lib/main.dart`, `lib/app.dart`, `lib/app_constants.dart` | Starts Flutter, sets app theme, decides whether to show auth or dashboard |
| Screens | `lib/screens/auth_screen.dart`, `lib/screens/dashboard_screen.dart`, `lib/screens/player_screen.dart` | Main user flows and page layouts |
| State | `lib/state/session_state.dart`, `lib/state/player_state.dart` | In-memory login state and audio playback state |
| Services | `lib/services/auth_service.dart`, `lib/services/upload_service.dart` | HTTP calls to Flask backend |
| Models | `lib/models/app_user.dart`, `lib/models/track.dart` | Convert backend JSON into Dart objects |
| Widgets | `lib/widgets/` | Reusable player UI, waveform, track lists, dialogs, buttons |
| Backend API | `backend/app.py` | Routes, validation, uploads, deletes, file serving |
| Backend config | `backend/config.py` | Database URL, upload folder, max file size, master password |
| Backend models | `backend/models.py` | SQLAlchemy `User` and `Track` tables |

## How Everything Works

### 1. App Startup

```text
main.dart
  -> runApp(SixtySevenApp)
  -> MaterialApp uses AppTheme
  -> SessionState is created with Provider
  -> if user is logged in: DashboardScreen
  -> if user is not logged in: AuthScreen
```

At startup, the app has no persisted login token. `SessionState` keeps the signed-in user only while the app is running.

### 2. Authentication Flow

```text
User fills registration form
  -> AuthService.register sends POST /register
  -> Flask validates fields
  -> Flask hashes password
  -> Flask creates inactive user
  -> Flask returns activation_url
  -> Flutter shows Activate now button
  -> AuthService.activate sends POST /activate/<token>
  -> Flask marks user as active
  -> user can log in
```

Important details:

- Passwords are stored as hashes using Werkzeug.
- New users are inactive until activation.
- Activation links are simulated for local demos instead of sent by real email.
- Activation tokens expire after 30 minutes.
- The developer master password can bypass activation for local testing.

### 3. Login Flow

```text
User enters username and password
  -> AuthService.login sends POST /login
  -> Flask checks username
  -> Flask checks password hash or developer master password
  -> Flask returns user JSON
  -> Flutter stores AppUser in SessionState
  -> DashboardScreen appears
```

The backend does not issue JWTs or browser cookies. This keeps the app simple for a local demo, but it also means login state is not persistent after restarting the app.

### 4. Dashboard Routing

After login, the dashboard changes based on the user's role:

```text
Artist user
  -> Upload tab
  -> Discovery tab

Listener user
  -> Library tab
  -> Discovery tab
```

Artists see a public upload workflow. Listeners see a private library workflow. Both roles can use Discovery to browse and play public tracks.

### 5. Listener Private Upload Flow

```text
Listener clicks Upload
  -> Flutter opens file picker
  -> user chooses MP3
  -> UploadService.uploadTrack sends multipart POST /upload
  -> visibility = private
  -> owner_id = current user id
  -> Flask validates MP3 and size
  -> Flask saves file to uploads folder
  -> Flask stores Track row in SQLite
  -> Flutter refreshes private library
```

Private uploads are fetched with:

```text
GET /tracks?scope=private&user_id=<listener_id>
```

### 6. Artist Public Upload Flow

```text
Artist enters title and genre
  -> artist chooses MP3
  -> UploadService.uploadTrack sends multipart POST /upload
  -> visibility = public
  -> owner_id = current user id
  -> title and genre are required
  -> Flask verifies owner is an artist
  -> Flask saves file and track metadata
  -> Flutter switches to Discovery
```

Public uploads are fetched with:

```text
GET /tracks?scope=public
```

### 7. Playback Flow

```text
User clicks a track
  -> Flutter builds file URL /tracks/<id>/file
  -> PlayerState.loadWebUrl sets audioplayers UrlSource
  -> backend serves MP3 with send_from_directory
  -> player starts playback
  -> PlayerState listens for duration, position, and completion events
  -> UI updates progress bar, duration, waveform, and play state
```

The player can also load a local MP3 file directly through the file picker. In that case, Flutter converts the selected bytes into a data URI and plays it without uploading first.

### 8. Track Deletion Flow

```text
User clicks delete
  -> Flutter asks for confirmation
  -> UploadService.deleteTrack sends DELETE /tracks/<id>
  -> Flask finds track row
  -> Flask deletes MP3 file from uploads folder if it exists
  -> Flask deletes database row
  -> Flutter refreshes the list
```

The UI only shows delete actions for tracks the user is allowed to delete in the current view.

## Frontend Architecture

### Flutter App Shell

`SixtySevenApp` creates the top-level `MaterialApp`, applies the shared dark theme, disables the debug banner, and switches between authentication and dashboard views based on `SessionState`.

```text
SixtySevenApp
  -> ChangeNotifierProvider<SessionState>
  -> Consumer<SessionState>
  -> AuthScreen or DashboardScreen
```

### State Management

The app uses Provider with two main `ChangeNotifier` classes:

| State Class | Purpose | Key Data |
| --- | --- | --- |
| `SessionState` | Tracks the signed-in user | `AppUser? user`, `isAuthenticated` |
| `PlayerState` | Controls audio playback | file name, duration, position, volume, muted state, playing state |

`SessionState` is global at the app level. `PlayerState` is created around the player/dashboard area so playback controls and waveform widgets can react to the same audio state.

### Frontend Services

The frontend keeps API logic out of widgets by using service classes:

| Service | Backend Routes Used | Purpose |
| --- | --- | --- |
| `AuthService` | `/register`, `/login`, `/activate/<token>`, `/password-reset` | Account and auth-related calls |
| `UploadService` | `/upload`, `/tracks`, `/tracks/<id>` | Upload, fetch, and delete track calls |

This separation keeps screens focused on user interaction and layout instead of raw HTTP code.

### Main Screens

| Screen | Role |
| --- | --- |
| `AuthScreen` | Login, registration, activation message, password reset request |
| `DashboardScreen` | Role-based navigation, library, artist upload, discovery, embedded player |
| `PlayerScreen` | Standalone player view with local file management |

### Player Widgets

| Widget | Purpose |
| --- | --- |
| `WaveformArt` | Animated waveform-style visual that reacts to playing state and progress |
| `TrackInfoSection` | Shows current track title and duration |
| `ProgressBar` | Seek slider and elapsed/total time |
| `ControlsRow` | Play/pause, mute, and volume |
| `FileManagementSection` | Local file selection, private upload, uploaded track list |
| `UploadedTracksDialog` | Alternate uploaded-track management UI |

## Backend Architecture

### Flask App Setup

The backend starts in `backend/app.py`:

```text
create_app()
  -> read config
  -> create Flask app
  -> enable CORS
  -> configure SQLAlchemy
  -> create upload folder
  -> create database tables
  -> run SQLite schema compatibility checks
  -> register API routes
```

The backend runs locally at:

```text
http://127.0.0.1:5000
```

### Backend Responsibilities

- Validate registration and upload input.
- Hash and check passwords.
- Create account activation and reset tokens.
- Enforce artist-only public uploads.
- Store user and track metadata in the database.
- Save MP3 files to disk.
- Return track metadata as JSON.
- Serve MP3 files back to the Flutter app.
- Delete track rows and files together.

### Database Tables

#### `users`

| Column | Meaning |
| --- | --- |
| `id` | Primary key |
| `first_name`, `surname` | User profile name |
| `email` | Unique email address |
| `username` | Unique username |
| `password_hash` | Hashed password |
| `role` | `artist` or `listener` |
| `is_active` | Whether account activation is complete |
| `activation_token`, `activation_sent_at` | Activation flow fields |
| `reset_token`, `reset_sent_at` | Password reset flow fields |
| `created_at` | Account creation timestamp |

#### `tracks`

| Column | Meaning |
| --- | --- |
| `id` | Primary key |
| `title` | Track display title |
| `genre` | Optional/private or required/public genre |
| `artist`, `album` | Optional metadata accepted by backend |
| `file_name` | Saved MP3 filename in uploads folder |
| `duration_seconds` | Optional duration metadata |
| `is_public` | Discovery visibility flag |
| `owner_id` | User who uploaded the track |
| `uploaded_at` | Upload timestamp |

### File Storage

The database stores metadata only. MP3 audio files are stored separately in the upload folder:

```text
backend/uploads/
  track-name.mp3
  duplicate-name_a1b2c3d4.mp3
```

If a file name already exists, the backend adds a random suffix so existing uploads are not overwritten.

## Data Flow Diagrams

### Register And Activate

```text
Flutter AuthScreen
  -> POST /register
  -> Flask validates input
  -> SQLAlchemy inserts inactive user
  -> response includes activation_url
  -> Flutter shows Activate now
  -> POST /activate/<token>
  -> SQLAlchemy updates user.is_active = true
```

### Upload A Track

```text
Flutter file picker
  -> selected MP3 bytes
  -> multipart POST /upload
  -> Flask checks file extension and size
  -> Flask checks role and visibility rules
  -> file saved to backend/uploads
  -> Track row saved to SQLite
  -> Flutter refreshes list with GET /tracks
```

### Play A Track

```text
Flutter track list item
  -> PlayerState.loadWebUrl
  -> audioplayers requests /tracks/<id>/file
  -> Flask sends MP3 file
  -> PlayerState receives stream events
  -> widgets rebuild through Provider
```

### Delete A Track

```text
Flutter delete button
  -> confirmation dialog
  -> DELETE /tracks/<id>
  -> Flask deletes MP3 from uploads folder
  -> Flask deletes Track database row
  -> Flutter refreshes library/discovery list
```

## Validation And Rules

### Account Validation

- Required fields: first name, surname, email, username, password, role.
- First name and surname allow letters, spaces, and hyphens.
- Email must end in `@gmail.com`.
- Username is limited to 50 characters.
- Username rejects `<` and `>` input.
- Role must be `artist` or `listener`.
- Password must be at least 8 characters and include:
  - one letter
  - one digit
  - one special character from `! ? # $ % ^ & * @ - + =`

### Upload Validation

- Request must include a file.
- File name cannot be empty.
- File extension must be `.mp3`.
- Upload size is limited by `MAX_CONTENT_LENGTH`, default 20 MB.
- Public uploads require title and genre.
- Only artist accounts can upload public tracks.
- Title and genre reject `<` and `>` input.

## API Reference

Base URL:

```text
http://127.0.0.1:5000
```

| Method | Route | Purpose |
| --- | --- | --- |
| `GET` | `/health` | Check whether backend is running |
| `POST` | `/register` | Create inactive account and return activation URL |
| `POST` | `/login` | Authenticate username and password |
| `GET` or `POST` | `/activate/<token>` | Activate account |
| `POST` | `/password-reset` | Simulate reset link creation |
| `GET` | `/tracks` | List tracks with optional filters |
| `GET` | `/tracks/<id>` | Fetch one track record |
| `GET` | `/tracks/<id>/file` | Serve MP3 file |
| `POST` | `/upload` | Upload MP3 and save metadata |
| `DELETE` | `/tracks/<id>` | Delete track metadata and MP3 file |

### Track Query Examples

```text
GET /tracks?scope=public
GET /tracks?scope=private&user_id=1
GET /tracks?user_id=1
```

### Upload Form Fields

| Field | Required | Notes |
| --- | --- | --- |
| `file` | Yes | MP3 file |
| `owner_id` | Yes | Current user id |
| `visibility` | Yes | `private` or `public` |
| `title` | Public uploads only | Defaults to filename for private uploads |
| `genre` | Public uploads only | Stored as track genre |
| `artist` | No | Optional metadata |
| `album` | No | Optional metadata |
| `duration_seconds` | No | Optional metadata |

## Project Structure

```text
music_player/
  lib/
    app.dart                  Flutter app shell and auth/dashboard routing
    app_constants.dart        Shared app display name
    main.dart                 Flutter entry point
    models/
      app_user.dart           User JSON model
      track.dart              Track JSON model and formatted date helper
    screens/
      auth_screen.dart        Login, register, activation, reset UI
      dashboard_screen.dart   Role-based library/upload/discovery UI
      player_screen.dart      Standalone player screen
    services/
      auth_service.dart       Auth HTTP calls
      upload_service.dart     Track HTTP calls and backend base URL
    state/
      session_state.dart      Current user state
      player_state.dart       Audio player state and controls
    theme/
      app_theme.dart          App colors, buttons, inputs, navigation styling
    widgets/
      controls_row.dart
      load_button.dart
      progress_bar.dart
      progress_section.dart
      track_info_section.dart
      uploaded_tracks_dialog.dart
      volume_row.dart
      waveform_art.dart
  backend/
    app.py                    Flask app, routes, validation, file handling
    config.py                 Environment-driven backend settings
    models.py                 SQLAlchemy User and Track models
    requirements.txt          Python dependencies
  linux/                      Linux desktop runner files
  windows/                    Windows desktop runner files
  test/                       Flutter widget smoke test
```

## Tech Stack

| Area | Technology | Why It Is Used |
| --- | --- | --- |
| UI | Flutter desktop | Cross-platform desktop interface |
| UI style | Material 3 | Consistent controls, inputs, navigation, and theming |
| State | Provider | Simple reactive state for session and player |
| Audio | audioplayers | MP3 playback from local data URI or backend URL |
| Files | file_picker | Desktop MP3 selection |
| HTTP | http | JSON and multipart API calls |
| Backend | Flask | Lightweight local API server |
| Database ORM | Flask-SQLAlchemy | User and track persistence |
| Passwords | Werkzeug security helpers | Password hashing and verification |
| Storage | SQLite plus local files | Simple local development setup |

## Run Locally

### Requirements

- Flutter SDK with desktop support enabled.
- Python 3.10 or newer recommended.
- Linux desktop dependencies for Flutter Linux builds, or Windows for Windows builds.

Check Flutter desktop devices:

```bash
flutter devices
```

### Start The Backend

```bash
cd backend
python -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python app.py
```

### Start The Flutter App

In another terminal:

```bash
flutter pub get
flutter run -d linux
```

### Windows Commands

Backend:

```powershell
cd backend
python -m venv .venv
.venv\Scripts\activate
python -m pip install -r requirements.txt
python app.py
```

Flutter:

```powershell
flutter pub get
flutter run -d windows
```

The Flutter client expects the backend at:

```text
http://127.0.0.1:5000
```

Change `backendBaseUrl` in `lib/services/upload_service.dart` if the backend runs somewhere else.

## Backend Configuration

| Environment Variable | Default | Purpose |
| --- | --- | --- |
| `DATABASE_URL` | `sqlite:///backend/music_player.db` | Database connection |
| `UPLOAD_FOLDER` | `backend/uploads` | Where MP3 files are stored |
| `MAX_CONTENT_LENGTH` | `20971520` | Max request/upload size, 20 MB by default |
| `DEVELOPER_MASTER_PASSWORD` | `developer-master` | Demo master password |

Example:

```bash
DEVELOPER_MASTER_PASSWORD="change-me" python app.py
```

## Demo Script

Use this flow when presenting the project:

1. Start the Flask backend and show `/health`.
2. Start the Flutter desktop app.
3. Register a listener account.
4. Click `Activate now` to simulate email verification.
5. Log in as the listener.
6. Upload a private MP3 to the personal library.
7. Play the uploaded track and show the waveform/progress controls.
8. Log out.
9. Register or log in as an artist.
10. Upload a public MP3 with title and genre.
11. Open Discovery and show the public track.
12. Delete a track and show the list refresh.

## Useful Commands

Run Flutter checks:

```bash
flutter analyze
flutter test
```

Check Python syntax:

```bash
python -m compileall backend
```

Reset local demo data:

```bash
rm -f backend/music_player.db
rm -rf backend/uploads
```

The database and uploads folder are recreated when the backend starts and new tracks are uploaded.

## Current Limitations

- Activation and password reset are simulated locally instead of sending real emails.
- Login state is stored only in memory by `SessionState`.
- The backend does not issue JWTs, refresh tokens, or session cookies.
- The app is designed as a local demo, not a production deployment.
- Upload authorization is role-based, but there is no full request authentication token on each backend request.
- Only MP3 uploads are supported.

## Future Improvements

- Add real email delivery for activation and password reset.
- Add token-based authentication for backend requests.
- Persist login sessions securely.
- Add playlists, favorites, search, and genre filtering.
- Store track duration automatically by reading MP3 metadata.
- Add album artwork support.
- Add pagination for large libraries.
- Add cloud storage for uploaded files.
- Add deployment configuration for a hosted backend.

## Notes

- This is a local demo app, so it prioritizes clarity and easy setup.
- The package and native build identifiers still use technical `music_player` naming where Flutter and platform tooling expect identifier-safe names.
- Visible app branding uses `67 music player`.
