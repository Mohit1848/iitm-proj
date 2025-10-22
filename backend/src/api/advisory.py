"""Advisory generation from multimodal signals"""
from typing import Dict
from datetime import datetime


class AdvisoryEngine:
    """Generate actionable advisories from fused signals"""

    def __init__(self):
        self.thresholds = {
            "disease_alert": 0.7,
            "disease_watch": 0.4,
            "irrigation_min": 10.0,  # minimum liters
            "acoustic_alert": 0.8,
        }

    def generate(
        self,
        field_id: str,
        disease_result: Dict,
        irrigation_result: Dict,
        acoustic_result: Dict,
        fused_score: float,
    ) -> Dict:
        """
        Generate advisory from all signals

        Returns:
            {
                'field_id': str,
                'timestamp': str,
                'priority': str (high/medium/low),
                'actions': list[str],
                'reasons': list[str],
                'fused_score': float
            }
        """
        actions: list[str] = []
        reasons: list[str] = []
        priority = "low"

        # Disease advisory
        disease_prob = float(disease_result.get("disease_prob", 0.0))
        if disease_prob >= self.thresholds["disease_alert"]:
            actions.append(
                "⚠️ High disease risk detected. Inspect field and apply recommended treatment."
            )
            reasons.append(disease_result.get("reason", ""))
            priority = "high"
        elif disease_prob >= self.thresholds["disease_watch"]:
            actions.append(
                "👁️ Moderate disease indicators. Schedule inspection within 48 hours."
            )
            reasons.append(disease_result.get("reason", ""))
            if priority == "low":
                priority = "medium"

        # Irrigation advisory
        if not irrigation_result.get("suppress", False):
            liters = float(irrigation_result.get("liters", 0))
            duration = int(irrigation_result.get("duration_min", 0))
            if liters >= self.thresholds["irrigation_min"]:
                actions.append(
                    f"💧 Irrigate field for {duration} minutes (~{liters:.0f}L)."
                )
                reasons.append(irrigation_result.get("reason", ""))
                if priority == "low":
                    priority = "medium"
        else:
            actions.append("☔ Rain forecast. Irrigation postponed.")
            reasons.append(irrigation_result.get("reason", ""))

        # Acoustic advisory (supporting signal)
        acoustic_prob = float(acoustic_result.get("stress_prob", 0.0))
        if acoustic_prob >= self.thresholds["acoustic_alert"] and disease_prob < 0.5:
            actions.append(
                "🔊 Acoustic stress detected. Monitor plants closely for early signs."
            )
            reasons.append(acoustic_result.get("reason", ""))

        # Default if no actions
        if not actions:
            actions.append("✅ No immediate action required. Continue monitoring.")
            reasons.append("All parameters within normal range.")

        return {
            "field_id": field_id,
            "timestamp": datetime.now().isoformat(),
            "priority": priority,
            "fused_score": fused_score,
            "actions": actions,
            "reasons": reasons,
            "modality_scores": {
                "disease": disease_prob,
                "irrigation_need": irrigation_result.get("liters", 0) > 0,
                "acoustic_stress": acoustic_prob,
            },
        }


advisory_engine = AdvisoryEngine()