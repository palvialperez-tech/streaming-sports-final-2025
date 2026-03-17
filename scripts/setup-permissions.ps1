# scripts/setup-permissions.ps1
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Configurando permisos para Dataflow" -ForegroundColor Cyan
Write-Host "========================================="

$PROJECT_ID = "streaming-sports-final-2025"

# Obtener número del proyecto
$PROJECT_NUMBER = gcloud projects describe $PROJECT_ID --format="value(projectNumber)"
$COMPUTE_SA = "${PROJECT_NUMBER}-compute@developer.gserviceaccount.com"
$DATAFLOW_SA = "service-${PROJECT_NUMBER}@dataflow-service-producer-prod.iam.gserviceaccount.com"

Write-Host "`n📋 Cuentas de servicio:" -ForegroundColor Yellow
# scripts/setup-permissions-fixed.ps1
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Configurando permisos para Dataflow" -ForegroundColor Cyan
Write-Host "========================================="

$PROJECT_ID = "streaming-sports-final-2025"

# Obtener número del proyecto
Write-Host "`nObteniendo información del proyecto..." -ForegroundColor Yellow
$PROJECT_NUMBER = gcloud projects describe $PROJECT_ID --format="value(projectNumber)"
$COMPUTE_SA = "${PROJECT_NUMBER}-compute@developer.gserviceaccount.com"
$DATAFLOW_SA = "service-${PROJECT_NUMBER}@dataflow-service-producer-prod.iam.gserviceaccount.com"

Write-Host "`nCuentas de servicio:" -ForegroundColor Cyan
Write-Host "  Compute Engine SA: $COMPUTE_SA"
Write-Host "  Dataflow SA: $DATAFLOW_SA"

# 1. Dar permisos a la cuenta de Compute Engine
Write-Host "`nConfigurando permisos para Compute Engine SA..." -ForegroundColor Yellow

$roles = @(
    "roles/storage.admin",
    "roles/dataflow.admin", 
    "roles/pubsub.admin",
    "roles/bigquery.admin",
    "roles/iam.serviceAccountUser"
)

foreach ($role in $roles) {
    Write-Host "  Asignando $role..."
    gcloud projects add-iam-policy-binding $PROJECT_ID `
        --member="serviceAccount:$COMPUTE_SA" `
        --role="$role" --quiet 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "    ✅ Asignado" -ForegroundColor Green
    } else {
        Write-Host "    ⚠️  Ya estaba asignado o error" -ForegroundColor Yellow
    }
}

# 2. Dar permisos a la cuenta de Dataflow
Write-Host "`nConfigurando permisos para Dataflow SA..." -ForegroundColor Yellow

$dataflowRoles = @(
    "roles/storage.objectAdmin",
    "roles/pubsub.admin",
    "roles/bigquery.dataEditor"
)

foreach ($role in $dataflowRoles) {
    Write-Host "  Asignando $role..."
    gcloud projects add-iam-policy-binding $PROJECT_ID `
        --member="serviceAccount:$DATAFLOW_SA" `
        --role="$role" --quiet 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "    ✅ Asignado" -ForegroundColor Green
    } else {
        Write-Host "    ⚠️  Ya estaba asignado o error" -ForegroundColor Yellow
    }
}

# 3. Verificar permisos del bucket
Write-Host "`nConfigurando permisos en el bucket..." -ForegroundColor Yellow
$BUCKET_NAME = "${PROJECT_ID}-dataflow-temp"

# Verificar que el bucket existe
$bucketExists = gsutil ls gs://$BUCKET_NAME 2>$null
if ($bucketExists) {
    Write-Host "  Bucket encontrado: gs://$BUCKET_NAME"
    
    # Dar permisos en el bucket
    Write-Host "  Asignando permisos en el bucket..."
    gsutil iam ch "serviceAccount:${COMPUTE_SA}:objectAdmin" gs://$BUCKET_NAME 2>$null
    gsutil iam ch "serviceAccount:${DATAFLOW_SA}:objectAdmin" gs://$BUCKET_NAME 2>$null
    
    # Verificar permisos
    Write-Host "`nPermisos actuales del bucket:" -ForegroundColor Cyan
    gsutil iam get gs://$BUCKET_NAME | Select-Object -First 10
    
} else {
    Write-Host "  ❌ Error: Bucket no encontrado" -ForegroundColor Red
    Write-Host "  Creando bucket..."
    gsutil mb -l us-central1 -p $PROJECT_ID gs://$BUCKET_NAME
}

# 4. Verificar que la cuenta de servicio tiene acceso
Write-Host "`nVerificando acceso..." -ForegroundColor Yellow

# Probar subida al bucket
$testFile = "test-$(Get-Date -Format 'yyyyMMdd-HHmmss').txt"
echo "test" | gsutil cp - gs://$BUCKET_NAME/$testFile 2>$null
if ($LASTEXITCODE -eq 0) {
    Write-Host "  ✅ Puede escribir en el bucket" -ForegroundColor Green
    gsutil rm gs://$BUCKET_NAME/$testFile 2>$null
} else {
    Write-Host "  ❌ No puede escribir en el bucket" -ForegroundColor Red
}

Write-Host "`n=========================================" -ForegroundColor Green
Write-Host "Configuración completada" -ForegroundColor Green
Write-Host "========================================="
Write-Host "Espera 2 minutos para que los cambios se propaguen" -ForegroundColor Yellow