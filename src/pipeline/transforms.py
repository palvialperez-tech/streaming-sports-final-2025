# src/pipeline/transforms.py
import json
import logging
from datetime import datetime
from typing import Dict, Any, Iterator

import apache_beam as beam
from apache_beam.transforms.window import TimestampedValue

logger = logging.getLogger(__name__)

class ParseEventFn(beam.DoFn):
    """Parsea mensajes JSON de Pub/Sub"""
    
    def process(self, element: bytes) -> Iterator[Dict[str, Any]]:
        try:
            event = json.loads(element.decode('utf-8'))
            event['processing_time'] = datetime.utcnow().isoformat() + 'Z'
            
            # Valores por defecto
            for field in ['killer', 'victim', 'weapon', 'objective_id', 'winner']:
                event.setdefault(field, None)
            event.setdefault('points', 0)
            
            yield event
        except Exception as e:
            logger.error(f"Error parseando evento: {e}")

class AddTimestampFn(beam.DoFn):
    """Añade timestamp para ventanas temporales"""
    
    def process(self, element: Dict[str, Any]) -> Iterator[TimestampedValue]:
        try:
            from dateutil import parser
            timestamp = parser.parse(element['timestamp']).timestamp()
            yield TimestampedValue(element, timestamp)
        except Exception as e:
            logger.error(f"Error añadiendo timestamp: {e}")

class CalculatePlayerStatsFn(beam.DoFn):
    """Calcula estadísticas por jugador"""
    
    def process(self, element: Dict[str, Any], window=beam.DoFn.WindowParam) -> Iterator[Dict[str, Any]]:
        try:
            stats = {
                'player_id': element['player_id'],
                'team': element['team'],
                'window_start': window.start.to_utc_datetime().isoformat(),
                'window_end': window.end.to_utc_datetime().isoformat(),
                'total_points': element.get('points', 0),
                'eliminations': 1 if element['event_type'] == 'elimination' and 
                                      element.get('killer') == element['player_id'] else 0,
                'deaths': 1 if element['event_type'] == 'elimination' and 
                                element.get('victim') == element['player_id'] else 0,
                'objectives': 1 if element['event_type'] == 'objective_captured' else 0,
                'matches_played': 1 if element['event_type'] == 'match_end' else 0,
                'kdr': 0.0
            }
            
            # Calcular KDR
            if stats['deaths'] > 0:
                stats['kdr'] = stats['eliminations'] / stats['deaths']
            elif stats['eliminations'] > 0:
                stats['kdr'] = float(stats['eliminations'])
            
            yield stats
        except Exception as e:
            logger.error(f"Error calculando stats: {e}")

class FilterLateData(beam.DoFn):
    """Filtra datos tardíos (late data)"""
    
    def __init__(self, allowed_lateness_seconds: int = 60):
        self.allowed_lateness_seconds = allowed_lateness_seconds
    
    def process(self, element, timestamp=beam.DoFn.TimestampParam) -> Iterator[Any]:
        try:
            from datetime import datetime
            event_time = timestamp.to_utc_datetime()
            current_time = datetime.utcnow()
            
            lateness = (current_time - event_time).total_seconds()
            
            if lateness <= self.allowed_lateness_seconds:
                yield element
            else:
                logger.warning(f"Datos tardíos descartados: {lateness}s de retraso")
        except Exception as e:
            logger.error(f"Error filtrando datos: {e}")