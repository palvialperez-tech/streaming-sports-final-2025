# scripts/setup-credentials.ps1
Write-Host "========================================="
Write-Host "Configurando credenciales para Docker"
Write-Host "========================================="

$PROJECT_DIR = "C:\Users\PatoTrader\Proyectos_python\streaming-sports-final-2025"
$CREDS_SOURCE = "$env:APPDATA\gcloud\application_default_credentials.json"
$CREDS_DEST = "$PROJECT_DIR\credentials\credentials.json"
$DOCKER_CREDS_DIR = "$PROJECT_DIR\docker\credentials"

Write-Host "`nVerificando rutas:" -ForegroundColor Yellow
Write-Host "  Origen: $CREDS_SOURCE"
Write-Host "  Destino: $CREDS_DEST"
Write-Host "  Docker: $DOCKER_CREDS_DIR"

# Crear directorios necesarios
if (-not (Test-Path "$PROJECT_DIR\credentials")) {
    Write-Host "`nCreando directorio credentials..." -ForegroundColor Yellow
    New-Item -ItemType Directory -Path "$PROJECT_DIR\credentials" -Force | Out-Null
}

if (-not (Test-Path $DOCKER_CREDS_DIR)) {
    Write-Host "Creando directorio docker/credentials..." -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $DOCKER_CREDS_DIR -Force | Out-Null
}

# Copiar credenciales
if (Test-Path $CREDS_SOURCE) {
    Write-Host "`nCopiando credenciales..." -ForegroundColor Yellow
    Copy-Item $CREDS_SOURCE -Destination $CREDS_DEST -Force
    Copy-Item $CREDS_SOURCE -Destination "$DOCKER_CREDS_DIR\credentials.json" -Force
    Write-Host "✅ Credenciales copiadas exitosamente" -ForegroundColor Green
    Write-Host "   - $CREDS_DEST"
    Write-Host "   - $DOCKER_CREDS_DIR\credentials.json"
} else {
    Write-Host "`n❌ No se encontraron credenciales en $CREDS_SOURCE" -ForegroundColor Red
    Write-Host "Ejecutando gcloud auth application-default login..." -ForegroundColor Yellow
    gcloud auth application-default login
    
    # Intentar copiar después de login
    if (Test-Path $CREDS_SOURCE) {
        Copy-Item $CREDS_SOURCE -Destination $CREDS_DEST -Force
        Copy-Item $CREDS_SOURCE -Destination "$DOCKER_CREDS_DIR\credentials.json" -Force
        Write-Host "✅ Credenciales copiadas después del login" -ForegroundColor Green
    } else {
        Write-Host "❌ No se pudieron obtener credenciales" -ForegroundColor Red
        exit 1
    }
}

# Verificar el contenido (solo para debug)
if (Test-Path $CREDS_DEST) {
    Write-Host "`nVerificando credenciales..." -ForegroundColor Yellow
    try {
        $content = Get-Content $CREDS_DEST | ConvertFrom-Json
        Write-Host "✅ Archivo JSON válido" -ForegroundColor Green
        Write-Host "   Client email: $($content.client_email)"
        Write-Host "   Project ID: $($content.project_id)"
    } catch {
        Write-Host "❌ Error al leer el archivo JSON" -ForegroundColor Red
    }
}

Write-Host "`n========================================="
Write-Host "✅ Configuración completada" -ForegroundColor Green
Write-Host "========================================="
Write-Host "Ahora ejecuta:" -ForegroundColor Cyan
Write-Host "  docker-compose -f docker/docker-compose.yml down --remove-orphans"
Write-Host "  docker-compose -f docker/docker-compose.yml build --no-cache"
Write-Host "  docker-compose -f docker/docker-compose.yml up"