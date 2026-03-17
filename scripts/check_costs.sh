#!/bin/bash
# Script para verificar costos estimados en GCP
# Proyecto: streaming-sports-final-2025

echo "========================================="
echo "💰 Verificación de Costos GCP"
echo "Proyecto: streaming-sports-final-2025"
echo "========================================="

# Verificar facturación
echo "📊 Estado de facturación:"
gcloud billing projects describe streaming-sports-final-2025 --format="table(billingAccountName,billingEnabled)"

# Verificar uso de Pub/Sub
echo -e "\n📨 Uso de Pub/Sub:"
gcloud pubsub topics list-subscriptions esports-events-topic 2>/dev/null || echo "   No hay suscripciones activas"

# Verificar jobs de Dataflow activos
echo -e "\n🚀 Jobs de Dataflow activos:"
ACTIVE_JOBS=$(gcloud dataflow jobs list --region=us-central1 --status=active --format="table(JOB_ID,NAME,STATE)" 2>/dev/null | wc -l)
if [ $ACTIVE_JOBS -gt 1 ]; then
    gcloud dataflow jobs list --region=us-central1 --status=active --format="table(JOB_ID,NAME,STATE,CREATED_AT)"
else
    echo "   No hay jobs activos"
fi

# Verificar tamaño de tablas BigQuery
echo -e "\n📊 Tamaño de tablas BigQuery:"
bq query --nouse_legacy_sql "
SELECT 
  table_name,
  ROUND(size_bytes/pow(1024,3),2) as size_gb,
  row_count
FROM \`streaming-sports-final-2025.esports_analytics.INFORMATION_SCHEMA.TABLES\`
ORDER BY size_bytes DESC" 2>/dev/null || echo "   No hay tablas o no se puede acceder"

# Estimación de costos mensuales
echo -e "\n💰 Estimación de costos mensuales:"
echo "   (basado en 20 partidas/día, 50 eventos/partida)"
EVENTS_PER_DAY=1000
PUBSUB_COST=$(echo "$EVENTS_PER_DAY * 30 * 0.00000004" | bc -l)
BQ_STORAGE_COST=0.05  # Estimado
DATAFLOW_COST=1.50     # Estimado (~30 minutos de procesamiento)

printf "   - Pub/Sub: \$$%.4f USD\n" $PUBSUB_COST
printf "   - BigQuery: \$$%.2f USD\n" $BQ_STORAGE_COST
printf "   - Dataflow: \$$%.2f USD\n" $DATAFLOW_COST
printf "   - TOTAL ESTIMADO: \$$%.2f USD/mes\n" $(echo "$PUBSUB_COST + $BQ_STORAGE_COST + $DATAFLOW_COST" | bc -l)

echo ""
echo "✅ Verificación completada"