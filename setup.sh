#!/usr/bin/env bash
set -e

echo "[*] Activating environment..."
source venv/bin/activate

echo "[*] Installing dependencies..."
pip install --upgrade pip
pip install -r requirements.txt || true

echo "[*] Running migrations..."
export DJANGO_SETTINGS_MODULE=config.env.dev
python src/manage.py migrate

echo "[*] Starting development server..."
python src/manage.py runserver 0.0.0.0:8000
