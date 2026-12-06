# 67 music player - Presentation Outline

## Slide 1: Title

67 music player  
Group 5 - Singh, Erdembat

## Slide 2: Project Goal

Build a desktop MP3 player where listeners can manage private music and artists can publish public tracks for discovery.

## Slide 3: User Roles

- Listener: private library, private uploads, playback, discovery.
- Artist: public uploads, discovery, playback.

## Slide 4: Main Features

- Registration and login.
- Simulated account activation.
- Simulated password reset.
- MP3 upload.
- Personal library.
- Public discovery feed.
- Audio playback controls.
- Track deletion.

## Slide 5: System Architecture

Flutter desktop app communicates with a Flask API. The backend stores metadata in SQLite and stores MP3 files in a local uploads folder.

## Slide 6: Frontend

- Flutter Material 3 UI.
- Provider state management.
- `SessionState` for logged-in user.
- `PlayerState` for playback.
- Reusable player widgets.

## Slide 7: Backend

- Flask routes for auth, tracks, upload, and delete.
- SQLAlchemy models for users and tracks.
- Werkzeug password hashing.
- Validation for accounts and uploads.

## Slide 8: Database

- `users` table stores account data and role.
- `tracks` table stores metadata and file references.
- MP3 files are stored separately in `backend/uploads`.

## Slide 9: Upload Flow

1. User selects MP3.
2. Flutter sends multipart request.
3. Backend validates file and role.
4. Backend saves file and metadata.
5. Flutter refreshes list.

## Slide 10: Playback Flow

1. User clicks track.
2. Flutter requests `/tracks/<id>/file`.
3. Flask serves MP3.
4. Audio player updates UI state.

## Slide 11: Demo Plan

1. Start backend.
2. Start Flutter app.
3. Register and activate listener.
4. Upload private track.
5. Play track.
6. Register or log in as artist.
7. Upload public track.
8. Show Discovery.
9. Delete track.

## Slide 12: Limitations

- Local demo only.
- Simulated email flows.
- No persistent login tokens.
- Only MP3 files supported.

## Slide 13: Future Work

- Real email delivery.
- JWT/session authentication.
- Playlists and favorites.
- Search and filtering.
- Album artwork.
- Cloud deployment.

## Slide 14: Conclusion

67 music player demonstrates a complete desktop app workflow with frontend, backend, database, file upload, role-based behavior, and audio playback.
