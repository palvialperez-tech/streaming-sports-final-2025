# src/pipeline/dataflow_pipeline.py
import logging
from datetime import datetime

import apache_beam as beam
from apache_beam.options.pipeline_options import PipelineOptions
from apache_beam.transforms.trigger import AfterWatermark, AfterProcessingTime, Repeatedly, AccumulationMode

from config.settings import (
    PROJECT_ID, REGION, BUCKET_NAME,
    PUBSUB_SUBSCRIPTION, BQ_DATASET, BQ_TABLES
)
from src.pipeline.transforms import (
    ParseEventFn, AddTimestampFn,
    CalculatePlayerStatsFn, FilterLateData
)
from src.pipeline.options import get_pipeline_options
from src.bigquery.schema import RAW_EVENTS_SCHEMA, PLAYER_STATS_SCHEMA

logger = logging.getLogger(__name__)

def run():
    """Ejecuta el pipeline de streaming"""
    
    # Obtener opciones configuradas
    options = get_pipeline_options(
        project_id=PROJECT_ID,
        region=REGION,
        bucket_name=BUCKET_NAME,
        job_name=f"esports-pipeline-{datetime.now().strftime('%Y%m%d-%H%M%S')}"
    )
    
    logger.info(f"\n{'='*60}")
    logger.info(f"🚀 Iniciando pipeline en: {PROJECT_ID}")
    logger.info(f"📡 Suscripción: {PUBSUB_SUBSCRIPTION}")
    logger.info(f"📊 Dataset: {BQ_DATASET}")
    logger.info(f"{'='*60}\n")
    
    with beam.Pipeline(options=options) as p:
        
        # 1. Leer de Pub/Sub
        messages = (p 
            | "Leer de Pub/Sub" >> beam.io.ReadFromPubSub(
                subscription=PUBSUB_SUBSCRIPTION,
                with_attributes=False
            )
        )
        
        # 2. Parsear eventos
        events = (messages 
            | "Parsear JSON" >> beam.ParDo(ParseEventFn())
            | "Añadir Timestamp" >> beam.ParDo(AddTimestampFn())
            | "Filtrar datos tardíos" >> beam.ParDo(FilterLateData(allowed_lateness_seconds=120))
        )
        
        # 3. Escribir eventos crudos en BigQuery
        _ = (events 
            | "Escribir eventos crudos" >> beam.io.WriteToBigQuery(
                table=f"{PROJECT_ID}:{BQ_DATASET}.{BQ_TABLES['raw_events']}",
                schema=RAW_EVENTS_SCHEMA,
                write_disposition=beam.io.BigQueryDisposition.WRITE_APPEND,
                create_disposition=beam.io.BigQueryDisposition.CREATE_IF_NEEDED,
                method="STREAMING_INSERTS"
            )
        )
        
        # 4. Calcular estadísticas por ventana fija de 1 minuto
        player_stats = (events
            | "Ventanas fijas de 1 minuto" >> beam.WindowInto(
                beam.window.FixedWindows(60),
                trigger=AfterWatermark(
                    early=AfterProcessingTime(10),
                    late=AfterProcessingTime(30)
                ),
                accumulation_mode=AccumulationMode.DISCARDING,
                allowed_lateness=120
            )
            | "Calcular stats por jugador" >> beam.ParDo(CalculatePlayerStatsFn())
        )
        
        # 5. Escribir estadísticas en BigQuery
        _ = (player_stats
            | "Escribir stats jugadores" >> beam.io.WriteToBigQuery(
                table=f"{PROJECT_ID}:{BQ_DATASET}.{BQ_TABLES['player_stats']}",
                schema=PLAYER_STATS_SCHEMA,
                write_disposition=beam.io.BigQueryDisposition.WRITE_APPEND,
                create_disposition=beam.io.BigQueryDisposition.CREATE_IF_NEEDED,
                method="STREAMING_INSERTS"
            )
        )
        
        # 6. Contador simple de eventos (sin CombineGlobally)
        _ = (events
            | "Ventana para conteo" >> beam.WindowInto(
                beam.window.FixedWindows(60),
                trigger=AfterWatermark(
                    early=AfterProcessingTime(10)
                ),
                accumulation_mode=AccumulationMode.DISCARDING
            )
            | "Crear pares (clave, valor)" >> beam.Map(lambda x: ("total", 1))
            | "Sumar por ventana" >> beam.CombinePerKey(sum)
            | "Log conteo" >> beam.Map(
                lambda x: logger.info(f"📊 Eventos en último minuto: {x[1]}")
            )
        )
        
        logger.info("✅ Pipeline construido exitosamente")

if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO)
    run()