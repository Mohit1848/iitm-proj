"""Irrigation recommendation model"""
from typing import Dict, Any
import sys
from pathlib import Path

# Add parent to path for imports
sys.path.append(str(Path(__file__).parent.parent))

from utils.et0_calculator import ET0Calculator
from utils.config import config


class IrrigationModel:
    """Calculate irrigation needs using FAO-56 ET0"""

    def __init__(self) -> None:
        self.calculator = ET0Calculator()

    def predict(
        self,
        field_id: str,
        weather: Dict[str, Any],
        soil: Dict[str, Any],
        crop: str = "tomato",
        stage: str = "mid",
        field_area_m2: float = 1000,
    ) -> Dict[str, Any]:
        """
        Calculate irrigation recommendation

        Returns:
            {
                'field_id': str,
                'liters': float,
                'duration_min': int,
                'suppress': bool,
                'reason': str,
                'et0_mm': float,
                'etc_mm': float,
                'kc': float
            }
        """
        # Extract weather data
        daily_list = weather.get("daily", [])
        daily = daily_list[0] if daily_list else {}
        hourly_next_24 = weather.get("hourly", [])[:24]

        # Get temperature (convert from Kelvin)
        temp = daily.get("temp", {})
        temp_c = float(temp.get("day", 303)) - 273.15
        temp_min_c = float(temp.get("min", 299)) - 273.15
        temp_max_c = float(temp.get("max", 307)) - 273.15

        # Get other parameters
        rh = float(daily.get("humidity", 70))
        wind_speed = float(daily.get("wind_speed", 2.5))

        # Solar radiation estimate (simplified)
        solar_radiation = 20.0  # MJ/m²/day typical for tropical
        latitude = float(weather.get("lat", 19.07))

        # Calculate ET0
        et0 = self.calculator.calculate_et0(
            temp_c=temp_c,
            temp_min_c=temp_min_c,
            temp_max_c=temp_max_c,
            rh_percent=rh,
            wind_speed_ms=wind_speed,
            solar_radiation_mjm2=solar_radiation,
            latitude=latitude,
            elevation_m=100,
        )

        # Get crop coefficient
        kc = float(config.get_kc(crop, stage))

        # Calculate ETc
        etc = self.calculator.calculate_etc(et0, kc)

        # Get soil moisture and forecast rain
        soil_moisture = float(soil.get("current_moisture", 0.25))
        rain_forecast = float(sum(h.get("rain", {}).get("1h", 0) for h in hourly_next_24))

        # Calculate irrigation need
        result = self.calculator.irrigation_need(
            etc_mm=etc,
            soil_moisture=soil_moisture,
            sm_min=0.25,
            rain_forecast_mm=rain_forecast,
            field_area_m2=field_area_m2,
        )

        result["field_id"] = field_id
        result["et0_mm"] = round(float(et0), 2)
        result["etc_mm"] = round(float(etc), 2)
        result["kc"] = kc
        return result


irrigation_model = IrrigationModel()
