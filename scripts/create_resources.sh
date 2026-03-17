#!/bin/bash
# Script para crear recursos en GCP
# Proyecto: streaming-sports-final-2025

echo "========================================="
echo "🚀 Creando recursos en GCP"
echo "Proyecto: streaming-sports-final-2025"
echo "========================================="

# Configurar proyecto
gcloud config set project streaming-sports-final-2025

# 1. Crear bucket para Dataflow
echo -e "\n📦 Creando bucket de Cloud Storage..."
gsutil mb -l us-central1 gs://streaming-sports-final-2025-dataflow-temp

# 2. Crear topic de Pub/Sub
echo -e "\n📨 Creando topic de Pub/Sub..."
gcloud pubsub topics create esports-events-topic

# 3. Crear suscripción
echo -e "\n📨 Creando suscripción..."
gcloud pubsub subscriptions create esports-events-topic-sub \
    --topic=esports-events-topic \
    --ack-deadline=60 \
    --message-retention-duration=1d

# 4. Crear dataset en BigQuery
echo -e "\n📊 Creando dataset en BigQuery..."
bq --location=US mk \
    --dataset \
    --description="Dataset para analítica de e-sports" \
    streaming-sports-final-2025:esports_analytics

# 5. Crear tablas en BigQuery
echo -e "\n📊 Creando tablas en BigQuery..."

# Tabla raw_events
bq mk --table \
    --schema=../src/bigquery/schemas/raw_events_schema.json \
    --time_partitioning_field=timestamp \
    --time_partitioning_type=DAY \
    --clustering_fields=team,game_map \
    streaming-sports-final-2025:esports_analytics.raw_events

# Tabla player_stats
bq mk --table \
    --schema=../src/bigquery/schemas/player_stats_schema.json \
    --time_partitioning_field=window_start \
    --time_partitioning_type=HOUR \
    --clustering_fields=team,player_id \
    streaming-sports-final-2025:esports_analytics.player_stats

# 6. Habilitar APIs necesarias
echo -e "\n🔌 Habilitando APIs..."
gcloud services enable \
    pubsub.googleapis.com \
    dataflow.googleapis.com \
    bigquery.googleapis.com \
    storage.googleapis.com \
    compute.googleapis.com

echo -e "\n✅ Recursos creados exitosamente!"
echo "========================================="