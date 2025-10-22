"""Image disease detection encoder (demo)"""
import numpy as np
from typing import Dict, Optional, Any
from pathlib import Path


class ImageEncoder:
    """Disease detection from crop images"""

    def __init__(self, model_path: Optional[Path] = None, demo_mode: bool = True) -> None:
        self.demo_mode = demo_mode
        self.model_path = model_path
        self.model = None
        if not demo_mode and model_path and model_path.exists():
            try:
                import tensorflow as tf
                self.model = tf.lite.Interpreter(model_path=str(model_path))
                self.model.allocate_tensors()
            except Exception as e:
                print(f"Model load failed, falling back to demo: {e}")
                self.demo_mode = True

    def predict(self, image_path: str, field_id: str) -> Dict[str, Any]:
        """
        Predict disease probability from image

        Returns:
            {
                'field_id': str,
                'disease_prob': float (0-1),
                'disease_type': str,
                'confidence': float,
                'reason': str
            }
        """
        if self.demo_mode:
            return self._demo_predict(field_id)
        # Real inference would go here
        # preprocess, run model, postprocess
        return self._demo_predict(field_id)

    def _demo_predict(self, field_id: str) -> Dict[str, Any]:
        """Generate demo prediction"""
        np.random.seed(hash(field_id) % 2**32)
        prob = float(np.random.beta(2, 5))  # Skewed toward lower values
        diseases = ['late_blight', 'early_blight', 'leaf_spot', 'healthy']
        weights = [0.15, 0.20, 0.15, 0.50]
        disease = str(np.random.choice(diseases, p=weights))
        confidence = float(np.random.uniform(0.7, 0.95))
        return {
            'field_id': field_id,
            'disease_prob': round(prob, 3),
            'disease_type': disease,
            'confidence': round(confidence, 3),
            'reason': f'CNN classifier detected {disease} patterns with {confidence:.1%} confidence (demo)'
        }


image_encoder = ImageEncoder(demo_mode=True)
