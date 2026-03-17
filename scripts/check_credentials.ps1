# scripts/check_credentials.ps1
Write-Host "🔍 Verificando credenciales de GCP" -ForegroundColor Cyan
Write-Host "=================================="

# Verificar gcloud instalado
$gcloudPath = Get-Command gcloud -ErrorAction SilentlyContinue
if ($gcloudPath) {
    Write-Host "✅ gcloud CLI encontrado" -ForegroundColor Green
} else {
    Write-Host "❌ gcloud CLI no encontrado" -ForegroundColor Red
    exit 1
}

# Verificar proyecto configurado
$project = gcloud config get-value project
if ($project -eq "streaming-sports-final-2025") {
    Write-Host "✅ Proyecto configurado: $project" -ForegroundColor Green
} else {
    Write-Host "❌ Proyecto incorrecto: $project" -ForegroundColor Red
    Write-Host "Configurando proyecto..."
    gcloud config set project streaming-sports-final-2025
}

# Verificar credenciales de aplicación
$adcPath = "$env:APPDATA\gcloud\application_default_credentials.json"
if (Test-Path $adcPath) {
    Write-Host "✅ Credenciales ADC encontradas" -ForegroundColor Green
    
    # Copiar al proyecto
    $projectCreds = "C:\Users\PatoTrader\Proyectos_python\streaming-sports-final-2025\credentials\credentials.json"
    if (!(Test-Path (Split-Path $projectCreds))) {
        New-Item -ItemType Directory -Force -Path (Split-Path $projectCreds) | Out-Null
    }
    Copy-Item $adcPath -Destination $projectCreds -Force
    Write-Host "✅ Credenciales copiadas al proyecto" -ForegroundColor Green
} else {
    Write-Host "❌ Credenciales ADC no encontradas" -ForegroundColor Red
    Write-Host "Ejecutando 'gcloud auth application-default login'..."
    gcloud auth application-default login
}

# Verificar acceso a APIs
Write-Host "`n🔌 Verificando APIs..."
$apis = @("pubsub", "bigquery", "dataflow")
foreach ($api in $apis) {
    $status = gcloud services list --enabled --filter="config.name:$api.googleapis.com" --format="value(config.name)"
    if ($status) {
        Write-Host "✅ $api.googleapis.com" -ForegroundColor Green
    } else {
        Write-Host "❌ $api.googleapis.com" -ForegroundColor Red
    }
}

Write-Host "`n✅ Verificación completada" -ForegroundColor Green