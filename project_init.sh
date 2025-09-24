#!/usr/bin/env bash
set -euo pipefail

# ----------------------------
# Project init script (idempotent)
# Run this INSIDE your existing ats_clean_onion repo
# ----------------------------

DJANGO_PROJECT="core"
REPO_ROOT="$(pwd)"   # must be run at repo root (ats_clean_onion)
VENV_BIN="$REPO_ROOT/venv/bin"
DJANGO_ADMIN="$VENV_BIN/django-admin"

CONTEXTS=(candidate job_requisition application interview assessment offer workflow user)

echo "[*] Repo root: $REPO_ROOT"

# ----------------------------
# 1) Ensure virtualenv exists and is activated (create if missing)
# ----------------------------
if [ ! -d "$REPO_ROOT/venv" ]; then
  echo "[*] Creating virtualenv..."
  python3 -m venv venv
fi

# activate venv in this script (so pip uses it)
# shellcheck disable=SC1090
source "$REPO_ROOT/venv/bin/activate"

# sanity check: django-admin present
if [ ! -x "$DJANGO_ADMIN" ]; then
  echo "[*] Installing Python deps (django, drf, djongo, pymongo...)"
  pip install --upgrade pip
  pip install django djangorestframework djongo python-decouple djangorestframework-simplejwt pymongo
fi

echo "[*] Using django-admin: $DJANGO_ADMIN"
"$DJANGO_ADMIN" --version || true

# ----------------------------
# 2) Create repo structure (safe / idempotent)
# ----------------------------
echo "[*] Creating base folders..."
mkdir -p shared/{events,infra,security,utils}
touch shared/events/__init__.py shared/infra/__init__.py shared/security/__init__.py shared/utils/__init__.py

mkdir -p config/env
mkdir -p tests/{unit,integration,function,e2e,load}
mkdir -p src
mkdir -p apps

# ----------------------------
# 3) Create Django project if missing
# ----------------------------
if [ ! -d "src/$DJANGO_PROJECT" ]; then
  echo "[*] Creating Django project 'src/$DJANGO_PROJECT'..."
  "$DJANGO_ADMIN" startproject "$DJANGO_PROJECT" src
else
  echo "[*] Django project src/$DJANGO_PROJECT already exists — skipping"
fi

# ----------------------------
# 4) Create apps (run startapp from INSIDE apps/)
# ----------------------------
echo "[*] Creating app scaffolds under apps/ (DDD dirs)..."
cd apps

for ctx in "${CONTEXTS[@]}"; do
  if [ -d "$ctx" ]; then
    echo "[*] App '$ctx' already exists — skipping"
    continue
  fi

  echo "[*] Creating Django app: $ctx"
  # use the venv django-admin by absolute path to avoid relative path confusion
  "$DJANGO_ADMIN" startapp "$ctx"

  # add DDD layer folders inside the new app
  mkdir -p "$ctx"/{domain,application,infrastructure,interface}
  touch "$ctx"/domain/__init__.py \
        "$ctx"/application/__init__.py \
        "$ctx"/infrastructure/__init__.py \
        "$ctx"/interface/__init__.py

  # serverless placeholder
  echo "# Serverless config for $ctx" > "$ctx/serverless.yml"
done

cd "$REPO_ROOT"

# ----------------------------
# 5) Create settings split (idempotent - will NOT overwrite if present)
# ----------------------------
SETTINGS_DIR="config/env"
mkdir -p "$SETTINGS_DIR"

create_file_if_missing() {
  local path="$1"
  local content="$2"
  if [ -f "$path" ]; then
    echo "[*] $path exists — skipping"
  else
    echo "[*] Creating $path"
    printf "%s\n" "$content" > "$path"
  fi
}

BASE_PY_CONTENT='from decouple import config
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent.parent / "src"

SECRET_KEY = config("SECRET_KEY", default="changeme")

DEBUG = config("DEBUG", default=True, cast=bool)
ALLOWED_HOSTS = ["*"]

INSTALLED_APPS = [
    "django.contrib.admin",
    "django.contrib.auth",
    "django.contrib.contenttypes",
    "django.contrib.sessions",
    "django.contrib.messages",
    "django.contrib.staticfiles",
    "rest_framework",
    # ATS apps
    "apps.candidate",
    "apps.job_requisition",
    "apps.application",
    "apps.interview",
    "apps.assessment",
    "apps.offer",
    "apps.workflow",
    "apps.user",
]

MIDDLEWARE = [
    "django.middleware.security.SecurityMiddleware",
    "django.contrib.sessions.middleware.SessionMiddleware",
    "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
    "django.contrib.auth.middleware.AuthenticationMiddleware",
    "django.contrib.messages.middleware.MessageMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
]

ROOT_URLCONF = "core.urls"
WSGI_APPLICATION = "core.wsgi.application"

DATABASES = {
    "default": {
        "ENGINE": "djongo",
        "NAME": config("MONGO_DB", default="atsdb"),
        "ENFORCE_SCHEMA": False,
        "CLIENT": {
            "host": config("MONGO_URI", default="mongodb://localhost:27017"),
        },
    }
}

REST_FRAMEWORK = {
    "DEFAULT_AUTHENTICATION_CLASSES": [
        "rest_framework_simplejwt.authentication.JWTAuthentication",
    ]
}
'

DEV_PY_CONTENT='from .base import *
DEBUG = True
'

TEST_PY_CONTENT='from .base import *
DEBUG = False
'

PROD_PY_CONTENT='from .base import *
DEBUG = False
ALLOWED_HOSTS = ["ats.example.com"]
'

create_file_if_missing "$SETTINGS_DIR/base.py" "$BASE_PY_CONTENT"
create_file_if_missing "$SETTINGS_DIR/dev.py" "$DEV_PY_CONTENT"
create_file_if_missing "$SETTINGS_DIR/test.py" "$TEST_PY_CONTENT"
create_file_if_missing "$SETTINGS_DIR/prod.py" "$PROD_PY_CONTENT"

# ----------------------------
# 6) .gitignore + README (do not overwrite existing)
# ----------------------------
create_file_if_missing ".gitignore" "venv/
__pycache__/
*.sqlite3
*.pyc
*.log
.env
"

create_file_if_missing "README.md" "# ATS Module Repo

Django + DRF + DDD + MongoDB (Djongo) for ATS system.
"

echo "[*] Project init complete!"
echo "Next steps:"
echo "  source venv/bin/activate"
echo "  export DJANGO_SETTINGS_MODULE=config.env.dev"
echo "  python src/manage.py migrate"
echo "  python src/manage.py runserver"
