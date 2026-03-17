#!/bin/bash
set -e

echo "========================================="
echo "Iniciando Pipeline de E-sports"
echo "Proyecto: streaming-sports-final-2025"
echo "========================================="

# Verificar credenciales
if [ ! -f "$GOOGLE_APPLICATION_CREDENTIALS" ]; then
    echo "ERROR: No se encontraron credenciales en $GOOGLE_APPLICATION_CREDENTIALS"
    exit 1
fi

# Activar service account
echo "Activando service account..."
if gcloud auth activate-service-account --key-file="$GOOGLE_APPLICATION_CREDENTIALS" 2>/dev/null; then
    echo "OK - Service account activada"
else
    echo "ERROR: No se pudo activar la service account"
    exit 1
fi

# Configurar proyecto
gcloud config set project $PROJECT_ID
echo "Proyecto configurado: $PROJECT_ID"

# Verificar cuenta activa
ACTIVE_ACCOUNT=$(gcloud auth list --filter=status:ACTIVE --format="value(account)")
if [ -z "$ACTIVE_ACCOUNT" ]; then
    echo "ERROR: No hay cuenta activa"
    exit 1
fi
echo "Cuenta activa: $ACTIVE_ACCOUNT"

# Verificar suscripcion
SUBSCRIPTION_NAME=$(echo $INPUT_SUBSCRIPTION | awk -F"/" '{print $NF}')
if ! gcloud pubsub subscriptions describe $SUBSCRIPTION_NAME --project=$PROJECT_ID &>/dev/null; then
    echo "Creando suscripcion $SUBSCRIPTION_NAME..."
    gcloud pubsub subscriptions create $SUBSCRIPTION_NAME \
        --topic=projects/$PROJECT_ID/topics/esports-events-topic \
        --project=$PROJECT_ID
else
    echo "Suscripcion $SUBSCRIPTION_NAME existe"
fi

# Ejecutar pipeline
echo "Ejecutando pipeline..."
if [ "$RUNNER" = "DataflowRunner" ]; then
    python -m src.pipeline.dataflow_pipeline --runner DataflowRunner
else
    python -m src.pipeline.dataflow_pipeline --runner DirectRunner
fi