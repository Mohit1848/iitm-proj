"""Plant acoustic stress detection (demo)"""
import numpy as np
from typing import Dict, Optional


class AcousticEncoder:
    """Detect plant stress from acoustic signals"""

    def __init__(self, demo_mode: bool = True) -> None:
        self.demo_mode = demo_mode

    def predict(self, audio_path: Optional[str] = None, field_id: str = 'field_1') -> Dict:
        """
        Predict stress from acoustic signal

        Returns:
            {
                'field_id': str,
                'stress_prob': float (0-1),
                'confidence': float,
                'reason': str
            }
        """
        if self.demo_mode:
            return self._demo_predict(field_id)
        # Real inference: load audio, extract mel-spectrogram, classify
        return self._demo_predict(field_id)

    def _demo_predict(self, field_id: str) -> Dict:
        """Generate demo acoustic prediction"""
        np.random.seed((hash(field_id) + 100) % 2**32)
        # Acoustic signal is auxiliary, lower probabilities
        stress = float(np.random.beta(1.5, 6))
        confidence = float(np.random.uniform(0.6, 0.85))
        high_band_energy = -20 + np.random.randn() * 5
        return {
            'field_id': field_id,
            'stress_prob': round(stress, 3),
            'confidence': round(confidence, 3),
            'reason': f'Ultrasonic band energy={high_band_energy:.1f}dB (demo)'
        }


acoustic_encoder = AcousticEncoder(demo_mode=True)
