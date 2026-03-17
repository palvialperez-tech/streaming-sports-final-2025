# scripts/fix-entrypoints.ps1
Write-Host "🔧 Corrigiendo entrypoints..." -ForegroundColor Cyan

$projectRoot = "C:\Users\PatoTrader\Proyectos_python\streaming-sports-final-2025"

# Función para crear archivo con formato Unix
function Create-UnixEntrypoint {
    param(
        [string]$FilePath,
        [string[]]$Lines
    )
    
    # Convertir a formato Unix (LF)
    $content = $Lines -join "`n"
    
    # Guardar con encoding UTF8 sin BOM
    [System.IO.File]::WriteAllText($FilePath, $content, [System.Text.UTF8Encoding]::new($false))
    
    Write-Host "✅ Creado: $FilePath" -ForegroundColor Green
}

# Crear entrypoint del pipeline
Create-UnixEntrypoint -FilePath "$projectRoot\docker\entrypoint.sh" -Lines @(
    '#!/bin/bash',
    'set -e',
    '',
    'echo "========================================="',
    'echo "🚀 Iniciando Pipeline de E-sports"',
    'echo "Proyecto: streaming-sports-final-2025"',
    'echo "========================================="',
    '',
    '# Verificar credenciales',
    'if [ ! -f "$GOOGLE_APPLICATION_CREDENTIALS" ]; then',
    '    echo "❌ ERROR: No se encontraron credenciales en $GOOGLE_APPLICATION_CREDENTIALS"',
    '    exit 1',
    'fi',
    '',
    '# Configurar gcloud',
    'gcloud auth activate-service-account --key-file="$GOOGLE_APPLICATION_CREDENTIALS" 2>/dev/null || {',
    '    echo "⚠️ Usando credenciales de usuario"',
    '}',
    '',
    'gcloud config set project $PROJECT_ID',
    'echo "✅ Cuenta configurada: $(gcloud config get-value account)"',
    '',
    '# Verificar suscripción',
    'SUBSCRIPTION_NAME=$(echo $INPUT_SUBSCRIPTION | awk -F"/" "{print \$NF}")',
    'if ! gcloud pubsub subscriptions describe $SUBSCRIPTION_NAME --project=$PROJECT_ID &>/dev/null; then',
    '    echo "📨 Creando suscripción $SUBSCRIPTION_NAME..."',
    '    gcloud pubsub subscriptions create $SUBSCRIPTION_NAME \',
    '        --topic=projects/$PROJECT_ID/topics/esports-events-topic \',
    '        --project=$PROJECT_ID',
    'fi',
    '',
    '# Ejecutar pipeline',
    'echo "🚀 Ejecutando pipeline..."',
    'if [ "$RUNNER" = "DataflowRunner" ]; then',
    '    python -m src.pipeline.dataflow_pipeline --runner DataflowRunner',
    'else',
    '    python -m src.pipeline.dataflow_pipeline --runner DirectRunner',
    'fi'
)

# Crear entrypoint del simulador
Create-UnixEntrypoint -FilePath "$projectRoot\docker\simulator-entrypoint.sh" -Lines @(
    '#!/bin/bash',
    'set -e',
    '',
    'echo "========================================="',
    'echo "🎮 Iniciando Simulador de E-sports"',
    'echo "Proyecto: streaming-sports-final-2025"',
    'echo "========================================="',
    '',
    '# Verificar credenciales',
    'if [ -f "$GOOGLE_APPLICATION_CREDENTIALS" ]; then',
    '    echo "✅ Credenciales encontradas"',
    '    gcloud auth activate-service-account --key-file="$GOOGLE_APPLICATION_CREDENTIALS" 2>/dev/null || true',
    '    gcloud config set project $PROJECT_ID 2>/dev/null || true',
    'fi',
    '',
    '# Verificar configuración',
    'echo "📁 Proyecto: $PROJECT_ID"',
    'echo "📨 Topic: $PUBSUB_TOPIC"',
    'echo "🎯 Máximo partidas: $MAX_MATCHES"',
    '',
    '# Crear topic si no existe',
    'gcloud pubsub topics describe projects/$PROJECT_ID/topics/$PUBSUB_TOPIC &>/dev/null || {',
    '    echo "📨 Creando topic $PUBSUB_TOPIC..."',
    '    gcloud pubsub topics create $PUBSUB_TOPIC --project=$PROJECT_ID',
    '}',
    '',
    '# Ejecutar simulador',
    'echo "🚀 Ejecutando simulador..."',
    'exec python -m src.simulator.publisher'
)

Write-Host "`n✅ Entrypoints corregidos. Ahora reconstruye las imágenes." -ForegroundColor Green