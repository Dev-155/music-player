-- 67 music player database schema
-- Target database: SQLite
-- The Flask backend can create these tables automatically with SQLAlchemy.

PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    first_name VARCHAR(80) NOT NULL,
    surname VARCHAR(80) NOT NULL,
    email VARCHAR(180) NOT NULL UNIQUE,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT 0,
    activation_token VARCHAR(120) UNIQUE,
    activation_sent_at DATETIME,
    reset_token VARCHAR(120) UNIQUE,
    reset_sent_at DATETIME,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS tracks (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title VARCHAR(180) NOT NULL,
    genre VARCHAR(50),
    artist VARCHAR(140),
    album VARCHAR(140),
    file_name VARCHAR(260) NOT NULL UNIQUE,
    duration_seconds INTEGER,
    is_public BOOLEAN NOT NULL DEFAULT 0,
    owner_id INTEGER,
    uploaded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(owner_id) REFERENCES users(id)
);

CREATE INDEX IF NOT EXISTS ix_tracks_uploaded_at ON tracks(uploaded_at);
CREATE INDEX IF NOT EXISTS ix_tracks_owner_id ON tracks(owner_id);
CREATE INDEX IF NOT EXISTS ix_tracks_is_public ON tracks(is_public);
