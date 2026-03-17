# src/bigquery/schema.py
"""
Esquemas de tablas para BigQuery
"""

RAW_EVENTS_SCHEMA = {
    "fields": [
        {"name": "event_id", "type": "STRING", "mode": "REQUIRED"},
        {"name": "event_type", "type": "STRING", "mode": "REQUIRED"},
        {"name": "player_id", "type": "STRING", "mode": "REQUIRED"},
        {"name": "team", "type": "STRING", "mode": "REQUIRED"},
        {"name": "timestamp", "type": "TIMESTAMP", "mode": "REQUIRED"},
        {"name": "processing_time", "type": "TIMESTAMP", "mode": "REQUIRED"},
        {"name": "game_map", "type": "STRING", "mode": "NULLABLE"},
        {"name": "killer", "type": "STRING", "mode": "NULLABLE"},
        {"name": "victim", "type": "STRING", "mode": "NULLABLE"},
        {"name": "weapon", "type": "STRING", "mode": "NULLABLE"},
        {"name": "points", "type": "INTEGER", "mode": "NULLABLE"},
        {"name": "objective_id", "type": "STRING", "mode": "NULLABLE"},
        {"name": "winner", "type": "STRING", "mode": "NULLABLE"}
    ]
}

PLAYER_STATS_SCHEMA = {
    "fields": [
        {"name": "player_id", "type": "STRING", "mode": "REQUIRED"},
        {"name": "team", "type": "STRING", "mode": "REQUIRED"},
        {"name": "window_start", "type": "TIMESTAMP", "mode": "REQUIRED"},
        {"name": "window_end", "type": "TIMESTAMP", "mode": "REQUIRED"},
        {"name": "total_points", "type": "INTEGER", "mode": "REQUIRED"},
        {"name": "eliminations", "type": "INTEGER", "mode": "REQUIRED"},
        {"name": "deaths", "type": "INTEGER", "mode": "REQUIRED"},
        {"name": "objectives", "type": "INTEGER", "mode": "REQUIRED"},
        {"name": "kdr", "type": "FLOAT", "mode": "REQUIRED"},
        {"name": "matches_played", "type": "INTEGER", "mode": "REQUIRED"}
    ]
}

TEAM_STATS_SCHEMA = {
    "fields": [
        {"name": "team", "type": "STRING", "mode": "REQUIRED"},
        {"name": "window_start", "type": "TIMESTAMP", "mode": "REQUIRED"},
        {"name": "window_end", "type": "TIMESTAMP", "mode": "REQUIRED"},
        {"name": "total_points", "type": "INTEGER", "mode": "REQUIRED"},
        {"name": "total_eliminations", "type": "INTEGER", "mode": "REQUIRED"},
        {"name": "matches_won", "type": "INTEGER", "mode": "REQUIRED"},
        {"name": "matches_played", "type": "INTEGER", "mode": "REQUIRED"},
        {"name": "win_rate", "type": "FLOAT", "mode": "REQUIRED"}
    ]
}