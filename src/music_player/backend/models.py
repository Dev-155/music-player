from datetime import datetime
from flask_sqlalchemy import SQLAlchemy


db = SQLAlchemy()


class User(db.Model):
    __tablename__ = 'users'

    id = db.Column(db.Integer, primary_key=True)
    first_name = db.Column(db.String(80), nullable=False)
    surname = db.Column(db.String(80), nullable=False)
    email = db.Column(db.String(180), nullable=False, unique=True)
    username = db.Column(db.String(50), nullable=False, unique=True)
    password_hash = db.Column(db.String(255), nullable=False)
    role = db.Column(db.String(20), nullable=False)
    is_active = db.Column(db.Boolean, nullable=False, default=False)
    activation_token = db.Column(db.String(120), nullable=True, unique=True)
    activation_sent_at = db.Column(db.DateTime, nullable=True)
    reset_token = db.Column(db.String(120), nullable=True, unique=True)
    reset_sent_at = db.Column(db.DateTime, nullable=True)
    created_at = db.Column(db.DateTime, nullable=False, default=datetime.utcnow)

    tracks = db.relationship('Track', backref='owner', lazy=True)

    def to_dict(self):
        return {
            'id': self.id,
            'first_name': self.first_name,
            'surname': self.surname,
            'email': self.email,
            'username': self.username,
            'role': self.role,
            'is_active': self.is_active,
        }


class Track(db.Model):
    __tablename__ = 'tracks'

    id = db.Column(db.Integer, primary_key=True)
    title = db.Column(db.String(180), nullable=False)
    genre = db.Column(db.String(50), nullable=True)
    artist = db.Column(db.String(140), nullable=True)
    album = db.Column(db.String(140), nullable=True)
    file_name = db.Column(db.String(260), nullable=False, unique=True)
    duration_seconds = db.Column(db.Integer, nullable=True)
    is_public = db.Column(db.Boolean, nullable=False, default=False)
    owner_id = db.Column(db.Integer, db.ForeignKey('users.id'), nullable=True)
    uploaded_at = db.Column(db.DateTime, nullable=False, default=datetime.utcnow)

    def to_dict(self):
        return {
            'id': self.id,
            'title': self.title,
            'genre': self.genre,
            'artist': self.artist,
            'album': self.album,
            'file_name': self.file_name,
            'duration_seconds': self.duration_seconds,
            'is_public': self.is_public,
            'owner_id': self.owner_id,
            'artist_username': self.owner.username if self.owner else self.artist,
            'uploaded_at': self.uploaded_at.isoformat(),
        }
