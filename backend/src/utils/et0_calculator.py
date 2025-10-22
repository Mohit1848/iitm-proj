"""
FAO-56 Penman-Monteith ET0 Calculator
Reference: FAO Irrigation and drainage paper 56
"""
import math
from typing import Dict, Any


class ET0Calculator:
    """Calculate reference evapotranspiration using FAO-56 Penman-Monteith"""

    @staticmethod
    def calculate_et0(
        temp_c: float,
        temp_min_c: float,
        temp_max_c: float,
        rh_percent: float,
        wind_speed_ms: float,
        solar_radiation_mjm2: float,
        latitude: float,
        elevation_m: float = 100,
        day_of_year: int = 180,
    ) -> float:
        """
        Calculate daily ET0 in mm/day

        Args:
            temp_c: Mean daily temperature (°C)
            temp_min_c: Minimum daily temperature (°C)
            temp_max_c: Maximum daily temperature (°C)
            rh_percent: Mean relative humidity (%)
            wind_speed_ms: Wind speed at 2m height (m/s)
            solar_radiation_mjm2: Solar radiation (MJ/m²/day)
            latitude: Latitude in decimal degrees
            elevation_m: Elevation above sea level (m)
            day_of_year: Julian day (1-365)
        Returns:
            ET0 in mm/day
        """
        # Atmospheric pressure (kPa)
        P = 101.3 * ((293 - 0.0065 * elevation_m) / 293) ** 5.26
        # Psychrometric constant (kPa/°C)
        gamma = 0.000665 * P
        # Saturation vapor pressure (kPa)
        es_tmax = 0.6108 * math.exp((17.27 * temp_max_c) / (temp_max_c + 237.3))
        es_tmin = 0.6108 * math.exp((17.27 * temp_min_c) / (temp_min_c + 237.3))
        es = (es_tmax + es_tmin) / 2.0
        # Actual vapor pressure (kPa)
        ea = es * (rh_percent / 100.0)
        # Slope of saturation vapor pressure curve (kPa/°C)
        delta = (4098 * es) / ((temp_c + 237.3) ** 2)
        # Net radiation (MJ/m²/day) - simplified using fixed albedo of 0.23
        Rn = solar_radiation_mjm2 * (1 - 0.23)
        # Soil heat flux (negligible for daily calculations)
        G = 0.0
        # ET0 calculation (mm/day)
        numerator = (
            0.408 * delta * (Rn - G)
            + gamma * (900.0 / (temp_c + 273.0)) * wind_speed_ms * (es - ea)
        )
        denominator = delta + gamma * (1.0 + 0.34 * wind_speed_ms)
        if denominator == 0:
            return 0.0
        et0 = numerator / denominator
        return max(0.0, float(et0))  # Ensure non-negative

    @staticmethod
    def calculate_etc(et0: float, kc: float) -> float:
        """Calculate crop evapotranspiration ETc = Kc * ET0"""
        return float(kc) * float(et0)

    @staticmethod
    def irrigation_need(
        etc_mm: float,
        soil_moisture: float,
        sm_min: float,
        rain_forecast_mm: float,
        field_area_m2: float = 1000,
    ) -> Dict[str, Any]:
        """
        Calculate irrigation requirement

        Returns dict with:
        - liters: water needed in liters
        - duration_min: irrigation duration at standard rate
        - suppress: whether to suppress due to rain
        - reason: explanation
        """
        # Suppress if significant rain expected
        if float(rain_forecast_mm) >= 5.0:
            return {
                "liters": 0.0,
                "duration_min": 0,
                "suppress": True,
                "reason": f"Rain forecast: {float(rain_forecast_mm):.1f}mm. Irrigation suppressed.",
            }

        # Calculate moisture deficit (as fraction)
        deficit = max(0.0, float(sm_min) - float(soil_moisture))

        # Total water need (mm) = ETc + deficit compensation (fraction * 100 mm)
        water_mm = float(etc_mm) + (deficit * 100.0)

        # Convert to liters for field area (1 mm over 1 m² = 1 liter)
        liters = water_mm * float(field_area_m2) / 1.0

        # Duration assuming 10 L/min flow rate
        duration_min = int(max(0.0, liters) / 10.0)

        reason = (
            f"ETc={float(etc_mm):.1f}mm, Soil moisture={float(soil_moisture):.2f}, "
            f"Deficit={deficit:.2f}"
        )

        return {
            "liters": round(max(0.0, liters), 1),
            "duration_min": duration_min,
            "suppress": False,
            "reason": reason,
        }
