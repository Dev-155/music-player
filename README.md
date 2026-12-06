# 67 Music Player — Cross-Platform Desktop App & Flask REST API

**Authors:** Devraj Singh & Zuchi Erdembat

A full-stack desktop MP3 player and music discovery platform built with a **Flutter** desktop frontend (Windows & Linux), a **Python/Flask** REST API, and an **SQLite** database via SQLAlchemy.

---

## Key Features

- **Role-Based Accounts:** Separate workflows for **Listeners** (private MP3 library) and **Artists** (public Discovery catalog).
- **Security & Validation:** Werkzeug password hashing, account activation & password-reset token flows, strict MP3 upload validation (extension, size, title, genre, and ownership).
- **Audio Streaming & UI:** Animated waveform art, play/pause/seek, duration tracking, mute, and volume controls via `audioplayers`.
- **Clean Separation:** Flutter communicates strictly via HTTP JSON and multipart uploads; Flask owns persistence, validation, and file serving.

---

## Architecture

```text
+------------------------------+
|      Flutter Desktop App     |
|  screens, widgets, providers |
+--------------+---------------+
               | HTTP JSON + multipart upload
               v
+------------------------------+
|          Flask API           |
| auth, validation, track API  |
+--------------+---------------+
        +------+--------+
        v               v
+--------------+  +----------------+
| SQLite DB    |  | uploads folder |
| users/tracks |  | MP3 files      |
+--------------+  +----------------+
```

---

## Documentation

- [Detailed Project Walkthrough](docs/project_readme.md)
- [System Design Specification](docs/system_design.md)
- [Database Schema](database/schema.sql)

---

## Running Locally

### 1. Backend (Flask)
```bash
cd src/music_player/backend
python -m venv .venv
# Activate venv, then:
pip install -r requirements.txt
python app.py
```

### 2. Frontend (Flutter Desktop)
```bash
cd src/music_player
flutter pub get
flutter run -d windows   # or -d linux
```
