# src/pipeline/dataflow_pipeline_simple.py
import logging
from datetime import datetime

import apache_beam as beam
from apache_beam.options.pipeline_options import PipelineOptions

from config.settings import (
    PROJECT_ID, REGION, BUCKET_NAME,
    PUBSUB_SUBSCRIPTION, BQ_DATASET, BQ_TABLES
)
from src.pipeline.transforms import ParseEventFn
from src.pipeline.options import get_pipeline_options
from src.bigquery.schema import RAW_EVENTS_SCHEMA

logger = logging.getLogger(__name__)

def run():
    """Versión simplificada del pipeline"""
    
    options = get_pipeline_options(
        project_id=PROJECT_ID,
        region=REGION,
        bucket_name=BUCKET_NAME,
        job_name=f"esports-simple-{datetime.now().strftime('%Y%m%d-%H%M%S')}"
    )
    
    logger.info(f"\n{'='*60}")
    logger.info(f"🚀 Iniciando pipeline simple en: {PROJECT_ID}")
    logger.info(f"{'='*60}\n")
    
    with beam.Pipeline(options=options) as p:
        
        messages = (p 
            | "Leer de Pub/Sub" >> beam.io.ReadFromPubSub(
                subscription=PUBSUB_SUBSCRIPTION,
                with_attributes=False
            )
        )
        
        events = (messages 
            | "Parsear JSON" >> beam.ParDo(ParseEventFn())
        )
        
        # Solo escribir eventos crudos
        _ = (events 
            | "Escribir a BigQuery" >> beam.io.WriteToBigQuery(
                table=f"{PROJECT_ID}:{BQ_DATASET}.{BQ_TABLES['raw_events']}",
                schema=RAW_EVENTS_SCHEMA,
                write_disposition=beam.io.BigQueryDisposition.WRITE_APPEND,
                create_disposition=beam.io.BigQueryDisposition.CREATE_IF_NEEDED,
                method="STREAMING_INSERTS"
            )
        )
        
        logger.info("✅ Pipeline simple construido")

if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO)
    run()