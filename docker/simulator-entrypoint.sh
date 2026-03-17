#!/bin/bash
set -e

echo "========================================="
echo "Iniciando Simulador de E-sports"
echo "Proyecto: streaming-sports-final-2025"
echo "========================================="

# Verificar credenciales
if [ -f "$GOOGLE_APPLICATION_CREDENTIALS" ]; then
    echo "Credenciales encontradas"
    
    # Activar service account
    if gcloud auth activate-service-account --key-file="$GOOGLE_APPLICATION_CREDENTIALS" 2>/dev/null; then
        echo "Service account activada"
    else
        echo "Usando credenciales ADC"
    fi
    
    gcloud config set project $PROJECT_ID
else
    echo "ADVERTENCIA: No hay archivo de credenciales"
fi

# Verificar cuenta activa
ACTIVE_ACCOUNT=$(gcloud auth list --filter=status:ACTIVE --format="value(account)" 2>/dev/null || echo "No active account")
echo "Cuenta activa: $ACTIVE_ACCOUNT"
echo "Proyecto: $PROJECT_ID"
echo "Topic: $PUBSUB_TOPIC"
echo "Max partidas: $MAX_MATCHES"

# Crear topic si no existe
if ! gcloud pubsub topics describe projects/$PROJECT_ID/topics/$PUBSUB_TOPIC &>/dev/null; then
    echo "Creando topic $PUBSUB_TOPIC..."
    gcloud pubsub topics create $PUBSUB_TOPIC --project=$PROJECT_ID
else
    echo "Topic $PUBSUB_TOPIC existe"
fi

# Ejecutar simulador
echo "Ejecutando simulador..."
exec python -m src.simulator.publisher