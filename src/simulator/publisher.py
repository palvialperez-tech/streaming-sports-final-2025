# src/simulator/publisher.py
import json
import random
import time
import logging
import signal
import sys
from datetime import datetime
from typing import Optional
import uuid

from google.cloud import pubsub_v1
from google.api_core import exceptions
import yaml
from pathlib import Path

from config.settings import PROJECT_ID, PUBSUB_TOPIC, SIMULATOR_CONFIG

logger = logging.getLogger(__name__)

class EventPublisher:
    """Publica eventos en Pub/Sub con límites configurables"""
    
    def __init__(self, 
                 project_id: str = PROJECT_ID, 
                 topic_id: str = PUBSUB_TOPIC,
                 config_path: Optional[str] = None):
        
        self.project_id = project_id
        self.topic_id = topic_id
        self.publisher = pubsub_v1.PublisherClient()
        self.topic_path = self.publisher.topic_path(project_id, topic_id)
        
        # Cargar configuración (ahora acepta config_path)
        self.config = self._load_config(config_path)
        self.max_matches = self.config.get('max_matches_per_run', 20)
        self.matches_published = 0
        self.events_published = 0
        
        # Generar jugadores
        self.players = self._generate_players()
        
        signal.signal(signal.SIGINT, self.signal_handler)
    
    def _load_config(self, config_path: Optional[str] = None) -> dict:
        """Carga configuración desde YAML, con opción de ruta personalizada"""
        
        # Si se proporciona una ruta específica, intentar usarla
        if config_path and Path(config_path).exists():
            try:
                with open(config_path, 'r', encoding='utf-8') as f:
                    config = yaml.safe_load(f)
                    logger.info(f"✅ Configuración cargada desde: {config_path}")
                    return config.get('simulator', {})
            except Exception as e:
                logger.warning(f"Error cargando {config_path}: {e}")
        
        # Buscar en ubicaciones por defecto
        possible_paths = [
            "config/config.yaml",
            "../config/config.yaml",
            str(Path(__file__).parent.parent.parent / "config" / "config.yaml")
        ]
        
        for path in possible_paths:
            if Path(path).exists():
                try:
                    with open(path, 'r', encoding='utf-8') as f:
                        config = yaml.safe_load(f)
                        logger.info(f"✅ Configuración cargada desde: {path}")
                        return config.get('simulator', {})
                except Exception as e:
                    logger.warning(f"Error cargando {path}: {e}")
        
        # Configuración por defecto
        logger.warning("⚠️ Usando configuración por defecto")
        return {
            'max_matches_per_run': 20,
            'max_events_per_match': 50,
            'events_per_second': 2,
            'players_per_team': 4,
            'teams': ['CyberHawks', 'QuantumRisers', 'NebulaKnights', 'AstroAssassins', 'GalaxyGliders'],
            'maps': ['Map_Core', 'Map_Station', 'Map_Asteroid', 'Map_Nexus'],
            'weapons': ['laser', 'missile', 'plasma', 'railgun']
        }
    
    def _generate_players(self) -> list:
        """Genera lista de jugadores"""
        players = []
        teams = self.config.get('teams', ['TeamA', 'TeamB'])
        players_per_team = self.config.get('players_per_team', 4)
        
        for team in teams:
            for i in range(1, players_per_team + 1):
                players.append(f"{team}_{i}")
        return players
    
    def ensure_topic_exists(self) -> bool:
        """Asegura que el topic existe"""
        try:
            self.publisher.get_topic(request={"topic": self.topic_path})
            logger.info(f"✅ Topic {self.topic_id} existe")
            return True
        except exceptions.NotFound:
            try:
                self.publisher.create_topic(request={"name": self.topic_path})
                logger.info(f"✅ Topic {self.topic_id} creado")
                return True
            except Exception as e:
                logger.error(f"❌ Error creando topic: {e}")
                return False
    
    def generate_event(self) -> dict:
        """Genera un evento aleatorio"""
        event_type = random.choice(['elimination', 'objective_captured', 'match_start', 'match_end'])
        player = random.choice(self.players)
        team = player.split('_')[0]
        
        event = {
            "event_id": str(uuid.uuid4()),
            "event_type": event_type,
            "player_id": player,
            "team": team,
            "timestamp": datetime.utcnow().isoformat() + "Z",
            "game_map": random.choice(self.config.get('maps', ['Map_Default'])),
            "points": 0
        }
        
        if event_type == "elimination":
            victim = random.choice([p for p in self.players if p != player])
            event.update({
                "killer": player,
                "victim": victim,
                "weapon": random.choice(self.config.get('weapons', ['laser'])),
                "points": 10
            })
        elif event_type == "objective_captured":
            event.update({
                "points": 25,
                "objective_id": f"obj_{random.randint(1,5)}"
            })
        elif event_type == "match_end":
            event.update({
                "points": 50 if random.random() > 0.5 else 0,
                "winner": team if random.random() > 0.5 else random.choice(self.config.get('teams', ['TeamA']))
            })
        
        return event
    
    def signal_handler(self, sig, frame):
        """Maneja Ctrl+C"""
        self.print_summary()
        sys.exit(0)
    
    def print_summary(self):
        """Imprime resumen de la ejecución"""
        logger.info("\n" + "="*50)
        logger.info("📊 RESUMEN DE EJECUCIÓN")
        logger.info("="*50)
        logger.info(f"🎮 Partidas publicadas: {self.matches_published}")
        logger.info(f"📊 Eventos publicados: {self.events_published}")
        if self.matches_published > 0:
            logger.info(f"📈 Promedio eventos/partida: {self.events_published/self.matches_published:.1f}")
        logger.info("="*50)
    
    def publish_continuously(self):
        """Publica eventos continuamente"""
        if not self.ensure_topic_exists():
            return
        
        logger.info(f"\n{'='*60}")
        logger.info(f"🎮 Simulador de E-sports - Proyecto: {self.project_id}")
        logger.info(f"{'='*60}")
        logger.info(f"📤 Publicando en: {self.topic_path}")
        logger.info(f"🎯 Límite máximo: {self.max_matches} partidas")
        logger.info(f"⚡ Velocidad: {self.config.get('events_per_second', 2)} eventos/segundo")
        logger.info(f"⏱️  Presiona Ctrl+C para detener antes del límite\n")
        
        try:
            while self.matches_published < self.max_matches:
                events_this_match = random.randint(10, 50)
                match_id = str(uuid.uuid4())[:8]
                
                logger.info(f"\n🎮 Partida #{self.matches_published + 1} [{match_id}] - {events_this_match} eventos")
                
                for i in range(events_this_match):
                    event = self.generate_event()
                    event['match_id'] = match_id
                    
                    try:
                        data = json.dumps(event).encode("utf-8")
                        future = self.publisher.publish(self.topic_path, data)
                        message_id = future.result(timeout=30)
                        self.events_published += 1
                        
                        if (i + 1) % 10 == 0 or i == events_this_match - 1:
                            logger.info(f"   📊 Evento {i+1}/{events_this_match}: {event['event_type']} - {event['player_id']} - {event['points']} pts")
                        
                        time.sleep(1.0 / self.config.get('events_per_second', 2))
                        
                    except Exception as e:
                        logger.error(f"Error publicando: {e}")
                
                self.matches_published += 1
                
                if self.matches_published < self.max_matches:
                    logger.info(f"⏳ Esperando 2 segundos antes de siguiente partida...")
                    time.sleep(2)
            
            logger.info(f"\n✅ LÍMITE ALCANZADO: {self.max_matches} partidas publicadas")
            self.print_summary()
            
        except KeyboardInterrupt:
            logger.info(f"\n\n🛑 Simulación interrumpida por el usuario")
            self.print_summary()
        except Exception as e:
            logger.error(f"❌ Error fatal: {e}")
            self.print_summary()

def main():
    """Función principal"""
    logging.basicConfig(
        level=logging.INFO,
        format='%(asctime)s - %(levelname)s - %(message)s',
        datefmt='%Y-%m-%d %H:%M:%S'
    )
    
    # Si quieres usar un archivo específico, pásalo como argumento
    # publisher = EventPublisher(config_path='config/config-minimal.yaml')
    publisher = EventPublisher()  # Usa la configuración por defecto
    publisher.publish_continuously()

if __name__ == "__main__":
    main()