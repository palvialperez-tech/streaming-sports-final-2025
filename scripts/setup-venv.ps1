# scripts/setup-venv.ps1
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Configurando entorno virtual" -ForegroundColor Cyan
Write-Host "========================================="

# Crear entorno virtual
if (-not (Test-Path "venv")) {
    Write-Host "`nCreando entorno virtual..." -ForegroundColor Yellow
    python -m venv venv --prompt="esports-env"
    Write-Host "✅ Entorno virtual creado" -ForegroundColor Green
} else {
    Write-Host "`n✅ Entorno virtual ya existe" -ForegroundColor Green
}

# Activar entorno virtual
Write-Host "`nActivando entorno virtual..." -ForegroundColor Yellow
& .\venv\Scripts\Activate.ps1

# Actualizar pip
Write-Host "`nActualizando pip..." -ForegroundColor Yellow
python -m pip install --upgrade pip

# Instalar dependencias
Write-Host "`nInstalando dependencias..." -ForegroundColor Yellow
$packages = @(
    "apache-beam[gcp]==2.53.0",
    "google-cloud-pubsub==2.21.0",
    "google-cloud-storage==2.14.0", 
    "google-cloud-bigquery==3.17.0",
    "numpy<1.25.0",
    "pandas>=2.0.0",
    "pyyaml",
    "python-dateutil"
)

foreach ($pkg in $packages) {
    Write-Host "  Instalando $pkg..."
    pip install $pkg
}

# Verificar instalación
Write-Host "`nVerificando instalación..." -ForegroundColor Yellow
python -c "import apache_beam as beam; print(f'✅ Apache Beam {beam.__version__}')"
python -c "from google.cloud import pubsub; print('✅ Google Cloud Pub/Sub')"

Write-Host "`n=========================================" -ForegroundColor Green
Write-Host "✅ Entorno virtual configurado correctamente" -ForegroundColor Green
Write-Host "========================================="
Write-Host "`nPara activar el entorno en el futuro, ejecuta:"
Write-Host "  .\venv\Scripts\Activate.ps1"