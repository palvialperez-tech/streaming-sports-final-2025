#!/bin/bash
# Script para ejecutar el simulador con control de límites
# Proyecto: streaming-sports-final-2025

echo "========================================="
echo "🎮 Simulador de E-sports con Límites"
echo "Proyecto: streaming-sports-final-2025"
echo "========================================="

# Cargar configuración
MAX_MATCHES=$(grep -A20 "simulator:" ../config/config.yaml | grep "max_matches_per_run" | awk '{print $2}')

echo "📊 Configuración actual:"
echo "   - Máximo partidas: $MAX_MATCHES"
echo "   - Entorno virtual: $(which python)"
echo ""

# Verificar credenciales GCP
if [ ! -f "$GOOGLE_APPLICATION_CREDENTIALS" ]; then
    echo "⚠️  GOOGLE_APPLICATION_CREDENTIALS no está configurado"
    echo "🔧 Usando credenciales de gcloud..."
    gcloud auth application-default login
fi

# Preguntar confirmación
read -p "¿Iniciar simulación? (s/n): " confirm
if [[ $confirm != "s" && $confirm != "S" ]]; then
    echo "❌ Simulación cancelada"
    exit 0
fi

# Ejecutar simulador
echo ""
python -m src.simulator.publisher

# Mostrar recordatorio de costos
echo ""
echo "⚠️  RECORDATORIO DE COSTOS GCP:"
echo "   - Pub/Sub: ~$0.00000004 por evento"
echo "   - Dataflow: ~$0.05 por hora (si está corriendo)"
echo "   - BigQuery: ~$0.0005 por GB consultado"
echo ""
echo "✅ Revisa costos en: https://console.cloud.google.com/billing"