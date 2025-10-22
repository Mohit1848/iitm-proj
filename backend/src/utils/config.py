"""Configuration management"""
import os
import json
from pathlib import Path
from typing import Dict, Any


class Config:
    """Application configuration"""

    def __init__(self) -> None:
        self.base_dir = Path(__file__).resolve().parent.parent.parent
        self.config_dir = self.base_dir / 'config'

        # Load configurations
        self.crop_kc: Dict[str, Any] = self._load_json('crop_kc.json')
        self.thresholds: Dict[str, Any] = self._load_json('thresholds.json')
        self.languages: Dict[str, Any] = self._load_json('languages.json')

        # API settings
        self.host = os.getenv('API_HOST', '0.0.0.0')
        self.port = int(os.getenv('API_PORT', '8000'))

        # External APIs
        self.openweather_key = os.getenv('OPENWEATHER_API_KEY', '')
        self.twilio_sid = os.getenv('TWILIO_ACCOUNT_SID', '')
        self.twilio_token = os.getenv('TWILIO_AUTH_TOKEN', '')
        self.twilio_from = os.getenv('TWILIO_FROM_NUMBER', '')

        # Demo mode
        self.demo_mode = os.getenv('DEMO_MODE', 'true').lower() == 'true'

    def _load_json(self, filename: str) -> Dict[str, Any]:
        """Load JSON config file, returning empty dict if missing/invalid"""
        path = self.config_dir / filename
        if not path.exists():
            return {}
        try:
            with path.open('r', encoding='utf-8') as f:
                return json.load(f)
        except Exception:
            return {}

    def get_kc(self, crop: str, stage: str) -> float:
        """Get crop coefficient for crop and growth stage with sensible fallback"""
        default_stage = self.crop_kc.get('default', {}).get(stage, 1.0)
        return float(self.crop_kc.get(crop, {}).get(stage, default_stage))


config = Config()
