"""Generate demo sensor data for offline testing"""
import numpy as np
import time
from datetime import datetime
from typing import Dict, List, Any


class DemoDataGenerator:
    """Generate realistic demo sensor data"""

    def __init__(self, seed: int = 42) -> None:
        self.seed = seed
        np.random.seed(seed)

    def generate_weather(self, lat: float = 19.07, lon: float = 72.88) -> Dict[str, Any]:
        """Generate demo weather data in an OpenWeather-like format"""
        base_temp = 30 + np.random.randn() * 2.0
        now = int(time.time())

        hourly: List[Dict[str, Any]] = []
        for h in range(48):  # 48 hour forecast
            temp_variation = 4 * np.sin(2 * np.pi * (h / 24))
            temp = base_temp + temp_variation + np.random.randn() * 0.5

            rh = float(
                np.clip(
                    65 + 15 * np.sin(2 * np.pi * ((h + 6) / 24)) + np.random.randn() * 5,
                    40,
                    95,
                )
            )
            wind = max(0.5, float(np.random.normal(2.5, 0.7)))

            # Chance of rain in afternoon hours
            rain = (
                max(0.0, float(np.random.normal(0.5, 1.0))) if 14 <= (h % 24) <= 18 else 0.0
            )

            hourly.append(
                {
                    "dt": now + 3600 * h,
                    "temp": temp + 273.15,  # Kelvin
                    "feels_like": temp + 273.15,
                    "humidity": rh,
                    "wind_speed": wind,
                    "rain": {"1h": rain} if rain > 0 else {},
                    "weather": [
                        {
                            "main": "Rain" if rain > 2 else "Clouds",
                            "description": "light rain" if rain > 0 else "few clouds",
                        }
                    ],
                }
            )

        daily_rain = float(sum(h.get("rain", {}).get("1h", 0) for h in hourly[:24]))

        daily: List[Dict[str, Any]] = [
            {
                "dt": now,
                "temp": {
                    "day": base_temp + 273.15,
                    "min": (base_temp - 4) + 273.15,
                    "max": (base_temp + 4) + 273.15,
                },
                "humidity": 70,
                "wind_speed": 2.5,
                "rain": daily_rain,
                "weather": [{"main": "Clouds", "description": "scattered clouds"}],
            }
        ]

        return {
            "lat": lat,
            "lon": lon,
            "timezone": "Asia/Kolkata",
            "hourly": hourly,
            "daily": daily,
        }

    def generate_soil(self, field_id: str = "field_1") -> Dict[str, Any]:
        """Generate demo soil sensor data"""
        hours = 24
        base_moisture = 0.28
        moisture_24h: List[float] = []

        for h in range(hours):
            # Decrease during day, increase at night
            diurnal = -0.04 * np.sin(2 * np.pi * (h / 24))
            noise = np.random.randn() * 0.01
            m = float(np.clip(base_moisture + diurnal + noise, 0.10, 0.45))
            moisture_24h.append(round(m, 3))

        return {
            "field_id": field_id,
            "timestamp": datetime.now().isoformat(),
            "moisture_24h": moisture_24h,
            "current_moisture": moisture_24h[-1],
            "pH": round(6.8 + float(np.random.randn()) * 0.2, 2),
            "npk": {
                "N": round(30 + float(np.random.randn()) * 5, 1),
                "P": round(12 + float(np.random.randn()) * 3, 1),
                "K": round(25 + float(np.random.randn()) * 4, 1),
            },
            "temperature_c": round(25 + float(np.random.randn()) * 2, 1),
        }

    def generate_field_data(self, num_fields: int = 3) -> List[Dict[str, Any]]:
        """Generate demo field metadata"""
        fields: List[Dict[str, Any]] = []
        crops = ["tomato", "wheat", "rice"]
        stages = ["initial", "development", "mid", "late"]

        for i in range(num_fields):
            fields.append(
                {
                    "field_id": f"field_{i+1}",
                    "name": f"Field {chr(65 + i)}",
                    "crop": crops[i % len(crops)],
                    "stage": stages[int(np.random.randint(0, len(stages)))],
                    "area_m2": int(1000 + np.random.randint(-200, 200)),
                    "lat": float(19.07 + np.random.randn() * 0.01),
                    "lon": float(72.88 + np.random.randn() * 0.01),
                    "sectors": [{"id": f"sector_{j+1}", "area_m2": 250} for j in range(4)],
                }
            )

        return fields


# Singleton instance
demo_gen = DemoDataGenerator()
