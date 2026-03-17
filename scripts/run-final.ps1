# scripts/run-final.ps1
Write-Host "========================================="
Write-Host "Ejecutando proyecto E-sports Pipeline"
Write-Host "Proyecto: streaming-sports-final-2025"
Write-Host "========================================="

# 1. Verificar credenciales
$credsPath = "C:\Users\PatoTrader\Proyectos_python\streaming-sports-final-2025\credentials\credentials.json"
if (-not (Test-Path $credsPath)) {
    Write-Host "ERROR: No se encuentran credenciales en $credsPath" -ForegroundColor Red
    Write-Host "Ejecuta primero: .\scripts\create-service-account.ps1" -ForegroundColor Yellow
    exit 1
}

# 2. Limpiar contenedores anteriores
Write-Host "`nLimpiando contenedores anteriores..." -ForegroundColor Yellow
docker-compose -f docker/docker-compose.yml down --remove-orphans -v 2>$null

# 3. Reconstruir
Write-Host "`nReconstruyendo imagenes..." -ForegroundColor Yellow
docker-compose -f docker/docker-compose.yml build --no-cache

# 4. Verificar entrypoints
Write-Host "`nVerificando entrypoints..." -ForegroundColor Yellow
$simulatorCheck = docker run --rm --entrypoint ls esports-simulator /entrypoint.sh 2>$null
if ($LASTEXITCODE -eq 0) {
    Write-Host "OK - Simulador: entrypoint existe" -ForegroundColor Green
} else {
    Write-Host "ERROR - Simulador: entrypoint no encontrado" -ForegroundColor Red
    exit 1
}

$pipelineCheck = docker run --rm --entrypoint ls esports-pipeline-local /entrypoint.sh 2>$null
if ($LASTEXITCODE -eq 0) {
    Write-Host "OK - Pipeline: entrypoint existe" -ForegroundColor Green
} else {
    Write-Host "ERROR - Pipeline: entrypoint no encontrado" -ForegroundColor Red
    exit 1
}

# 5. Ejecutar
Write-Host "`nIniciando servicios..." -ForegroundColor Green
Write-Host "Presiona Ctrl+C para detener"
Write-Host "========================================="
docker-compose -f docker/docker-compose.yml up