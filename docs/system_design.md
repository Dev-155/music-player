# 67 music player - Detailed System Design

## 1. Purpose

67 music player is a desktop music player and upload system. It lets listeners maintain private MP3 libraries and lets artists publish public tracks into a shared Discovery feed.

## 2. Architecture

```text
+------------------------------+
| Flutter desktop application  |
| screens, widgets, providers  |
+--------------+---------------+
               |
               | HTTP JSON and multipart requests
               v
+------------------------------+
| Flask backend API            |
| routes, validation, storage  |
+--------------+---------------+
               |
        +------+-------+
        |              |
        v              v
+-------------+  +----------------+
| SQLite DB   |  | uploads folder |
| metadata    |  | MP3 files      |
+-------------+  +----------------+
```

## 3. Frontend Design

The Flutter frontend is split into screens, widgets, services, models, state, and theme.

Key frontend responsibilities:

- Render login, registration, dashboard, player, library, upload, and discovery views.
- Keep the current user in `SessionState`.
- Keep playback information in `PlayerState`.
- Use `AuthService` and `UploadService` for backend requests.
- Convert backend JSON into `AppUser` and `Track` model objects.
- Play audio through the `audioplayers` package.

## 4. Backend Design

The Flask backend owns validation, persistence, and file serving.

Key backend responsibilities:

- Register users.
- Hash and verify passwords.
- Simulate account activation and password reset.
- Enforce listener/private and artist/public upload rules.
- Store track metadata in SQLite.
- Store MP3 files in the uploads directory.
- Serve MP3 files back to the Flutter player.
- Delete track metadata and files.

## 5. Data Model

### User

The `users` table stores identity, role, password hash, activation/reset data, and creation time.

Important fields:

- `email` and `username` are unique.
- `role` is either `artist` or `listener`.
- `is_active` controls whether normal login is allowed.
- `password_hash` stores a hashed password, not the plain password.

### Track

The `tracks` table stores display metadata and the filename of the MP3 saved on disk.

Important fields:

- `title` is the display title.
- `genre` is required for public artist uploads.
- `file_name` points to a file in the uploads directory.
- `is_public` determines whether the track appears in Discovery.
- `owner_id` links the track to the uploader.

## 6. Main Workflows

### Registration

1. User fills registration form.
2. Flutter posts JSON to `/register`.
3. Backend validates fields.
4. Backend hashes password and creates inactive user.
5. Backend returns an activation URL.
6. Flutter shows an activation action for local demo use.

### Login

1. User enters username and password.
2. Flutter posts JSON to `/login`.
3. Backend checks the password hash.
4. Backend rejects inactive users unless the developer master password is used.
5. Flutter stores the returned user object in `SessionState`.

### Upload

1. User selects an MP3 file.
2. Flutter sends multipart form data to `/upload`.
3. Backend checks extension, size, visibility, owner, title, and genre.
4. Backend saves the MP3 to the uploads folder.
5. Backend inserts a track row in SQLite.
6. Flutter refreshes the related list.

### Playback

1. User clicks a track.
2. Flutter asks the player to load `/tracks/<id>/file`.
3. Backend serves the MP3 file.
4. `PlayerState` receives playback progress and duration events.
5. Widgets update through Provider.

### Delete

1. User confirms deletion.
2. Flutter sends `DELETE /tracks/<id>`.
3. Backend removes the MP3 file if it exists.
4. Backend removes the track row.
5. Flutter refreshes the list.

## 7. Validation Rules

- Required registration fields cannot be empty.
- Names allow letters, spaces, and hyphens.
- Emails must end in `@gmail.com`.
- Passwords require at least 8 characters, a letter, a digit, and a special character.
- Usernames, titles, and genres reject `<` and `>` input.
- Uploads must be MP3 files.
- Public uploads require an artist account, title, and genre.

## 8. Security Notes

The project is designed as a local demo, not a production system.

Implemented:

- Password hashing.
- Basic input validation.
- File type restrictions.
- Maximum upload size.
- Role check for public uploads.

Not implemented:

- JWT or session-cookie authentication for every request.
- Persistent secure login.
- Real email delivery.
- Cloud storage.

## 9. Deployment Notes

For local use:

- Run Flask at `http://127.0.0.1:5000`.
- Run Flutter desktop app from source or release bundle.
- Keep backend running while using hosted tracks.

For production, the system would need real authentication tokens, real email service, HTTPS, deployment configuration, and persistent storage outside the local project directory.
