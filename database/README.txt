Database setup for 67 music player

The application uses SQLite by default. No separate database server is required.

Automatic setup:
1. Start the backend from src/music_player/backend.
2. The backend calls db.create_all() and creates the required tables.
3. The default database file is created as music_player.db in the backend directory.

Manual empty setup:
1. Install any SQLite command-line tool.
2. Run:

   sqlite3 music_player.db < schema.sql

3. Copy the created music_player.db into:

   src/music_player/backend/music_player.db

Demo database:
- If demo_database/music_player.db is present, it is a snapshot from local development.
- If demo_database/uploads exists, those MP3 files match the demo database track filenames.
- To use the demo data, copy music_player.db and uploads/ into src/music_player/backend/.

Environment variables:
- DATABASE_URL can override the SQLite path.
- UPLOAD_FOLDER can override where MP3 files are stored.
- MAX_CONTENT_LENGTH controls the maximum upload size.
