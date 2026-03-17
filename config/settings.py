# config/settings.py
import os
from pathlib import Path

# Rutas base
BASE_DIR = Path(__file__).parent.parent
SRC_DIR = BASE_DIR / "src"
DATA_DIR = BASE_DIR / "data"
LOGS_DIR = BASE_DIR / "logs"

# Configuración de GCP
PROJECT_ID = "streaming-sports-final-2025"
REGION = "us-central1"
ZONE = "us-central1-a"

# Pub/Sub
PUBSUB_TOPIC = "esports-events-topic"
PUBSUB_SUBSCRIPTION = f"projects/{PROJECT_ID}/subscriptions/{PUBSUB_TOPIC}-sub"

# BigQuery
BQ_DATASET = "esports_analytics"
BQ_TABLES = {
    "raw_events": "raw_events",
    "player_stats": "player_stats",
    "team_stats": "team_stats",
    "hourly_stats": "hourly_stats",
    "leaderboard": "leaderboard"
}

# Cloud Storage
BUCKET_NAME = f"{PROJECT_ID}-dataflow-temp"
BUCKET_PATHS = {
    "staging": f"gs://{BUCKET_NAME}/staging",
    "temp": f"gs://{BUCKET_NAME}/temp",
    "templates": f"gs://{BUCKET_NAME}/templates"
}

# Dataflow
DATAFLOW_CONFIG = {
    "job_name_prefix": "esports-pipeline",
    "machine_type": "n1-standard-2",
    "num_workers": 1,
    "max_num_workers": 5,
    "disk_size_gb": 30,
    "network": "default",
    "subnetwork": None
}

# Simulador
SIMULATOR_CONFIG = {
    "min_delay": 0.5,
    "max_delay": 2.0,
    "players_per_team": 4,
    "num_teams": 5
}

# Logging
LOGGING_CONFIG = {
    "level": "INFO",
    "format": "%(asctime)s - %(name)s - %(levelname)s - %(message)s",
    "file": LOGS_DIR / "pipeline.log"
}

# Crear directorios necesarios
LOGS_DIR.mkdir(exist_ok=True)
DATA_DIR.mkdir(exist_ok=True)