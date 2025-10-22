"""Multimodal late fusion"""
from typing import Dict, List, Optional


class LateFusion:
    """Late fusion of multimodal signals"""

    def __init__(self, weights: Optional[Dict[str, float]] = None) -> None:
        self.weights: Dict[str, float] = weights or {
            'disease': 0.5,
            'irrigation': 0.3,
            'acoustic': 0.2,
        }

    def fuse(self, signals: Dict[str, float]) -> float:
        """
        Fuse modality scores with weighted average

        Args:
            signals: Dict of modality_name -> score (0-1)
        Returns:
            Fused score (0-1)
        """
        available = {k: v for k, v in signals.items() if k in self.weights}
        if not available:
            return 0.0
        # Normalize weights for available modalities
        weight_sum = sum(self.weights[k] for k in available)
        if weight_sum == 0:
            return 0.0
        fused = sum(self.weights[k] * available[k] for k in available) / weight_sum
        return round(float(fused), 3)

    def explain(self, signals: Dict[str, float]) -> List[str]:
        """Generate explanation of fusion"""
        explanations: List[str] = []
        for modality, score in signals.items():
            if modality in self.weights:
                weight = self.weights[modality]
                explanations.append(
                    f"{modality}: score={score:.2f}, weight={weight:.2f}"
                )
        return explanations


fusion_engine = LateFusion()
