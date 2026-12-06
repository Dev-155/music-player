import os
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent

ALLOWED_EXTENSIONS = {'mp3'}
DEFAULT_UPLOAD_FOLDER = BASE_DIR / 'uploads'


def get_config():
    return {
        'DATABASE_URL': os.getenv(
            'DATABASE_URL',
            f"sqlite:///{BASE_DIR / 'music_player.db'}"
        ),
        'UPLOAD_FOLDER': os.getenv('UPLOAD_FOLDER', str(DEFAULT_UPLOAD_FOLDER)),
        'MAX_CONTENT_LENGTH': int(os.getenv('MAX_CONTENT_LENGTH', 20 * 1024 * 1024)),
        'DEVELOPER_MASTER_PASSWORD': os.getenv('DEVELOPER_MASTER_PASSWORD'),
    }
