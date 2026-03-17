# src/pipeline/options.py
from apache_beam.options.pipeline_options import PipelineOptions, GoogleCloudOptions, StandardOptions, WorkerOptions

def get_pipeline_options(project_id: str, region: str, bucket_name: str, job_name: str) -> PipelineOptions:
    """
    Configura las opciones del pipeline de Dataflow
    """
    options = PipelineOptions()
    
    # Configuración de Google Cloud
    google_cloud_options = options.view_as(GoogleCloudOptions)
    google_cloud_options.project = project_id
    google_cloud_options.region = region
    google_cloud_options.job_name = job_name
    google_cloud_options.staging_location = f'gs://{bucket_name}/staging'
    google_cloud_options.temp_location = f'gs://{bucket_name}/temp'
    
    # Configuración de workers
    worker_options = options.view_as(WorkerOptions)
    worker_options.num_workers = 1
    worker_options.max_num_workers = 3
    worker_options.machine_type = 'n1-standard-2'
    worker_options.disk_size_gb = 30
    
    # Configuración de streaming
    options.view_as(StandardOptions).streaming = True
    options.view_as(StandardOptions).runner = 'DataflowRunner'
    
    return options