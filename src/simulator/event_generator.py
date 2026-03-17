# src/simulator/event_generator.py
import random
import uuid
from datetime import datetime
from typing import Dict, Any, List, Optional
import yaml
from pathlib import Path
import os
import logging

logger = logging.getLogger(__name__)

class EventGenerator:
    """Generador de eventos de juego con límites configurables"""
    
    def __init__(self, config_path: str = None):
        self.config = self._load_config(config_path)
        self.players = self._generate_players()
        self.current_match_id = None
        self.events_per_match = 0
        self.max_events_per_match = self.config.get('max_events_per_match', 50)
        
    def _load_config(self, config_path: str = None) -> Dict:
        """Carga configuración desde YAML con manejo de encoding"""
        
        # Buscar en múltiples ubicaciones
        possible_paths = [
            config_path,
            "/app/config/config.yaml",
            "config/config.yaml",
            "../config/config.yaml",
            str(Path(__file__).parent.parent.parent / "config" / "config.yaml")
        ]
        
        for path in possible_paths:
            if path and Path(path).exists():
                try:
                    # Intentar con UTF-8 primero
                    with open(path, 'r', encoding='utf-8') as f:
                        config = yaml.safe_load(f)
                        logger.info(f"✅ Configuración cargada desde: {path}")
                        return config.get('simulator', {})
                except UnicodeDecodeError:
                    try:
                        # Si falla UTF-8, intentar con latin-1
                        with open(path, 'r', encoding='latin-1') as f:
                            config = yaml.safe_load(f)
                            logger.info(f"✅ Configuración cargada (latin-1) desde: {path}")
                            return config.get('simulator', {})
                    except Exception as e:
                        logger.warning(f"Error cargando {path}: {e}")
                except Exception as e:
                    logger.warning(f"Error cargando {path}: {e}")
        
        # Configuración por defecto si no se encuentra archivo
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
    
    def _generate_players(self) -> List[str]:
        """Genera lista de jugadores basada en configuración"""
        players = []
        teams = self.config.get('teams', ['TeamA', 'TeamB'])
        players_per_team = self.config.get('players_per_team', 4)
        
        for team in teams:
            for i in range(1, players_per_team + 1):
                players.append(f"{team}_{i}")
        return players
    
    def start_new_match(self) -> str:
        """Inicia una nueva partida y reinicia contadores"""
        self.current_match_id = str(uuid.uuid4())[:8]
        self.events_per_match = 0
        return self.current_match_id
    
    def is_match_complete(self) -> bool:
        """Verifica si la partida actual ha alcanzado el límite de eventos"""
        return self.events_per_match >= self.max_events_per_match
    
    def generate_event(self, force_match_start: bool = False) -> Optional[Dict[str, Any]]:
        """Genera un evento aleatorio respetando los límites"""
        if not self.current_match_id or self.is_match_complete() or force_match_start:
            self.start_new_match()
            event_type = "match_start"
        else:
            event_type = random.choices(
                ['elimination', 'objective_captured', 'match_end'],
                weights=[70, 25, 5],
                k=1
            )[0]
        
        player = random.choice(self.players)
        team = player.split('_')[0]
        
        event = {
            "event_id": str(uuid.uuid4()),
            "match_id": self.current_match_id,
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
            self.events_per_match += 1
            
        elif event_type == "objective_captured":
            event.update({
                "points": 25,
                "objective_id": f"obj_{random.randint(1,5)}"
            })
            self.events_per_match += 1
            
        elif event_type == "match_start":
            event.update({"points": 0})
            
        elif event_type == "match_end":
            event.update({
                "points": 50 if random.random() > 0.5 else 0,
                "winner": team if random.random() > 0.5 else random.choice(self.config.get('teams', ['TeamA'])),
                "total_events": self.events_per_match
            })
            self.events_per_match = self.max_events_per_match
        
        return event
    
    def generate_match_sequence(self) -> List[Dict[str, Any]]:
        """Genera una secuencia completa de eventos para una partida"""
        events = []
        self.start_new_match()
        
        # Evento de inicio
        events.append(self.generate_event(force_match_start=True))
        
        # Eventos durante la partida
        while not self.is_match_complete():
            event = self.generate_event()
            if event:
                events.append(event)
        
        return events
    
    def generate_batch(self, num_matches: int) -> List[Dict[str, Any]]:
        """Genera un lote de múltiples partidas"""
        all_events = []
        for _ in range(num_matches):
            match_events = self.generate_match_sequence()
            all_events.extend(match_events)
        return all_events