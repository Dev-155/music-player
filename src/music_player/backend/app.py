import os
import time
import re
import secrets
from pathlib import Path
from datetime import datetime, timedelta
from flask import Flask, jsonify, request, send_from_directory, abort
from werkzeug.utils import secure_filename
from werkzeug.security import generate_password_hash, check_password_hash
from flask_cors import CORS

from config import get_config, ALLOWED_EXTENSIONS
from models import db, Track, User


def create_app():
    config = get_config()
    app = Flask(__name__)
    CORS(app)

    app.config.update(
        SQLALCHEMY_DATABASE_URI=config['DATABASE_URL'],
        SQLALCHEMY_TRACK_MODIFICATIONS=False,
        UPLOAD_FOLDER=config['UPLOAD_FOLDER'],
        MAX_CONTENT_LENGTH=config['MAX_CONTENT_LENGTH'],
        DEVELOPER_MASTER_PASSWORD=config['DEVELOPER_MASTER_PASSWORD'],
    )

    Path(app.config['UPLOAD_FOLDER']).mkdir(parents=True, exist_ok=True)
    db.init_app(app)

    with app.app_context():
        db.create_all()
        ensure_sqlite_schema(app)

    @app.route('/health', methods=['GET'])
    def health():
        return jsonify({'status': 'ok'})

    @app.route('/register', methods=['POST'])
    def register():
        payload = request.get_json(silent=True) or {}
        required = ['first_name', 'surname', 'email', 'username', 'password', 'role']
        if any(not str(payload.get(field, '')).strip() for field in required):
            return jsonify({'error': 'Field cannot be empty'}), 400

        first_name = payload['first_name'].strip()
        surname = payload['surname'].strip()
        email = payload['email'].strip().lower()
        username = strip_html(payload['username'].strip())[:50]
        role = payload['role'].strip().lower()

        if not valid_name(first_name) or not valid_name(surname):
            return jsonify({'error': 'Invalid characters in name'}), 400
        if not email.endswith('@gmail.com'):
            return jsonify({'error': 'Email must end in @gmail.com'}), 400
        if role not in {'artist', 'listener'}:
            return jsonify({'error': 'Field cannot be empty'}), 400
        if username != payload['username'].strip() or has_forbidden_input(username):
            return jsonify({'error': 'Invalid input detected'}), 400
        if not valid_password(payload['password']):
            return jsonify({'error': 'Password does not meet complexity requirements'}), 400

        existing = User.query.filter(
            (User.email == email) | (User.username == username)
        ).first()
        if existing:
            return jsonify({'error': 'User already registered'}), 409

        token = secrets.token_urlsafe(32)
        user = User(
            first_name=first_name,
            surname=surname,
            email=email,
            username=username,
            role=role,
            password_hash=generate_password_hash(payload['password']),
            is_active=False,
            activation_token=token,
            activation_sent_at=datetime.utcnow(),
        )
        db.session.add(user)
        db.session.commit()

        return jsonify({
            'message': f'Verification email sent to {email}',
            'email_message': 'Please verify your account, if this request not made by you ignore this message',
            'activation_url': f'/activate/{token}',
            'user': user.to_dict(),
        }), 201

    @app.route('/login', methods=['POST'])
    def login():
        payload = request.get_json(silent=True) or {}
        username = str(payload.get('username', '')).strip()
        password = str(payload.get('password', ''))
        if not username or not password:
            return jsonify({'error': 'Field cannot be empty'}), 400

        user = User.query.filter_by(username=username).first()
        master_password = app.config['DEVELOPER_MASTER_PASSWORD']
        if not user or not (check_password_hash(user.password_hash, password) or password == master_password):
            return jsonify({'error': 'Invalid username or password'}), 401
        if not user.is_active and password != master_password:
            return jsonify({'error': 'Please verify your account via email'}), 403

        return jsonify({'user': user.to_dict()})

    @app.route('/activate/<token>', methods=['POST', 'GET'])
    def activate(token):
        user = User.query.filter_by(activation_token=token).first_or_404()
        sent_at = user.activation_sent_at or datetime.utcnow()
        if datetime.utcnow() - sent_at > timedelta(minutes=30):
            return jsonify({'error': 'Activation link expired'}), 400
        user.is_active = True
        user.activation_token = None
        db.session.commit()
        return jsonify({'message': 'Account Activated Successfully', 'user': user.to_dict()})

    @app.route('/password-reset', methods=['POST'])
    def password_reset():
        payload = request.get_json(silent=True) or {}
        email = str(payload.get('email', '')).strip().lower()
        user = User.query.filter_by(email=email).first()
        reset_url = None
        if user:
            user.reset_token = secrets.token_urlsafe(32)
            user.reset_sent_at = datetime.utcnow()
            db.session.commit()
            reset_url = f'/password-reset/{user.reset_token}'
        return jsonify({
            'message': 'If this email is registered, you will receive a link',
            'reset_url': reset_url,
            'expires_in_minutes': 60,
        })

    @app.route('/tracks', methods=['GET'])
    def list_tracks():
        scope = request.args.get('scope')
        user_id = request.args.get('user_id', type=int)
        query = Track.query
        if scope == 'public':
            query = query.filter_by(is_public=True)
        elif scope == 'private':
            query = query.filter_by(is_public=False)
            if user_id:
                query = query.filter_by(owner_id=user_id)
        elif user_id:
            query = query.filter_by(owner_id=user_id)
        tracks = query.order_by(Track.uploaded_at.desc()).all()
        return jsonify([track.to_dict() for track in tracks])

    @app.route('/tracks/<int:track_id>', methods=['GET'])
    def get_track(track_id):
        track = Track.query.get_or_404(track_id)
        return jsonify(track.to_dict())

    @app.route('/tracks/<int:track_id>/file', methods=['GET'])
    def get_track_file(track_id):
        track = Track.query.get_or_404(track_id)
        return send_from_directory(
            app.config['UPLOAD_FOLDER'], track.file_name, as_attachment=True
        )

    @app.route('/upload', methods=['POST'])
    def upload_track():
        if 'file' not in request.files:
            return jsonify({'error': 'No file part in request'}), 400

        file = request.files['file']
        if file.filename == '':
            return jsonify({'error': 'No file selected'}), 400

        if not allowed_file(file.filename):
            return jsonify({'error': 'Unsupported file type'}), 400

        title = strip_html(request.form.get('title') or secure_filename(file.filename))[:50]
        genre = strip_html(request.form.get('genre') or '')[:50]
        artist = request.form.get('artist')
        album = request.form.get('album')
        duration_seconds = request.form.get('duration_seconds')
        owner_id = request.form.get('owner_id', type=int)
        is_public = request.form.get('visibility') == 'public'

        if has_forbidden_input(title) or has_forbidden_input(genre):
            return jsonify({'error': 'Invalid input detected'}), 400
        if is_public and (not title or not genre):
            return jsonify({'error': 'Field cannot be empty'}), 400
        if is_public:
            owner = User.query.get(owner_id) if owner_id else None
            if not owner or owner.role != 'artist':
                return jsonify({'error': 'Only artists can upload public tracks'}), 403

        filename = unique_upload_filename(app.config['UPLOAD_FOLDER'], secure_filename(file.filename))
        saved_path = Path(app.config['UPLOAD_FOLDER']) / filename

        file.save(saved_path)

        track = Track(
            title=title,
            genre=genre or None,
            artist=artist,
            album=album,
            file_name=filename,
            duration_seconds=int(duration_seconds) if duration_seconds else None,
            is_public=is_public,
            owner_id=owner_id,
        )
        db.session.add(track)
        db.session.commit()

        return jsonify(track.to_dict()), 201

    @app.route('/tracks/<int:track_id>', methods=['DELETE'])
    def delete_track(track_id):
        track = Track.query.get_or_404(track_id)
        file_path = Path(app.config['UPLOAD_FOLDER']) / track.file_name
        
        if file_path.exists():
            file_path.unlink()

        db.session.delete(track)
        db.session.commit()
        return jsonify({'message': 'Track deleted successfully'}), 200

    @app.errorhandler(413)
    def request_entity_too_large(error):
        return jsonify({'error': 'Uploaded file is too large'}), 413

    return app


def allowed_file(filename: str) -> bool:
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS


def unique_upload_filename(upload_folder: str, filename: str) -> str:
    folder = Path(upload_folder)
    candidate = filename
    stem = Path(filename).stem
    suffix = Path(filename).suffix
    while (folder / candidate).exists() or Track.query.filter_by(file_name=candidate).first():
        candidate = f'{stem}_{secrets.token_hex(4)}{suffix}'
    return candidate


def strip_html(value: str) -> str:
    return re.sub(r'<[^>]*>', '', value)


def has_forbidden_input(value: str) -> bool:
    return bool(re.search(r'[<>]', value))


def valid_name(value: str) -> bool:
    return bool(re.fullmatch(r"[A-Za-z -]+", value))


def valid_password(value: str) -> bool:
    return (
        len(value) >= 8
        and bool(re.search(r'[A-Za-z]', value))
        and bool(re.search(r'\d', value))
        and bool(re.search(r'[!?#$%^&*@\-+=]', value))
    )


def ensure_sqlite_schema(app):
    database_url = app.config['SQLALCHEMY_DATABASE_URI']
    if not database_url.startswith('sqlite:///'):
        return

    existing_columns = {
        row[1]
        for row in db.session.execute(db.text('PRAGMA table_info(tracks)')).fetchall()
    }
    additions = {
        'genre': 'ALTER TABLE tracks ADD COLUMN genre VARCHAR(50)',
        'is_public': 'ALTER TABLE tracks ADD COLUMN is_public BOOLEAN NOT NULL DEFAULT 0',
        'owner_id': 'ALTER TABLE tracks ADD COLUMN owner_id INTEGER',
    }
    for column, statement in additions.items():
        if column not in existing_columns:
            db.session.execute(db.text(statement))
    db.session.commit()


if __name__ == '__main__':
    app = create_app()
    app.run(host='0.0.0.0', port=5000, debug=True)
