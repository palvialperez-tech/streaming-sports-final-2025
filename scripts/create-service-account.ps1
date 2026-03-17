# scripts/create-service-account.ps1
Write-Host "🔧 Creando Service Account para el proyecto..." -ForegroundColor Cyan

$PROJECT_ID = "streaming-sports-final-2025"
$SA_NAME = "esports-pipeline-sa"
$SA_EMAIL = "$SA_NAME@$PROJECT_ID.iam.gserviceaccount.com"

# Crear service account
gcloud iam service-accounts create $SA_NAME `
    --display-name="E-sports Pipeline Service Account" `
    --project=$PROJECT_ID

# Asignar roles necesarios
gcloud projects add-iam-policy-binding $PROJECT_ID `
    --member="serviceAccount:$SA_EMAIL" `
    --role="roles/pubsub.admin"

gcloud projects add-iam-policy-binding $PROJECT_ID `
    --member="serviceAccount:$SA_EMAIL" `
    --role="roles/bigquery.admin"

gcloud projects add-iam-policy-binding $PROJECT_ID `
    --member="serviceAccount:$SA_EMAIL" `
    --role="roles/dataflow.admin"

gcloud projects add-iam-policy-binding $PROJECT_ID `
    --member="serviceAccount:$SA_EMAIL" `
    --role="roles/storage.admin"

# Crear y descargar clave JSON
gcloud iam service-accounts keys create credentials.json `
    --iam-account="$SA_EMAIL" `
    --project=$PROJECT_ID

# Mover a la ubicación correcta
Move-Item -Path credentials.json -Destination "C:\Users\PatoTrader\Proyectos_python\streaming-sports-final-2025\credentials\credentials.json" -Force

Write-Host "✅ Service account creada y credenciales guardadas" -ForegroundColor Green