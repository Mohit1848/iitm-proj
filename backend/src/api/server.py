"""FastAPI server for PlantWhisperer Lite"""
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import Optional, Dict, Any
import sys
from pathlib import Path

# Add parent to path for imports (so models/data/utils are importable)
sys.path.append(str(Path(__file__).parent.parent))

from models.image_encoder import image_encoder
from models.irrigation_model import irrigation_model
from models.acoustic_encoder import acoustic_encoder
from models.fusion import fusion_engine
from api.advisory import advisory_engine
from data.demo_data import demo_gen
from utils.config import config
from utils.logger import logger

app = FastAPI(
    title="PlantWhisperer Lite API",
    description="Multimodal Agricultural Advisory System",
    version="1.0.0",
)

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Request/Response models
class AdvisoryRequest(BaseModel):
    field_id: str
    image_path: Optional[str] = None
    audio_path: Optional[str] = None
    use_demo_data: bool = True

class FieldInfo(BaseModel):
    field_id: str
    name: str
    crop: str
    stage: str
    area_m2: float
    lat: float
    lon: float

# ============= ROUTES =============

@app.get("/")
async def root() -> Dict[str, Any]:
    """API health check"""
    return {
        "service": "PlantWhisperer Lite",
        "status": "healthy",
        "version": "1.0.0",
        "demo_mode": config.demo_mode,
    }

@app.get("/fields")
async def get_fields() -> Dict[str, Any]:
    """Get all fields"""
    fields = demo_gen.generate_field_data(num_fields=3)
    return {"fields": fields, "count": len(fields)}

@app.get("/fields/{field_id}")
async def get_field(field_id: str) -> Dict[str, Any]:
    """Get single field details"""
    fields = demo_gen.generate_field_data()
    field = next((f for f in fields if f['field_id'] == field_id), None)
    if not field:
        raise HTTPException(status_code=404, detail="Field not found")
    return field

@app.get("/weather/{field_id}")
async def get_weather(field_id: str) -> Dict[str, Any]:
    """Get weather forecast for field"""
    fields = demo_gen.generate_field_data()
    field = next((f for f in fields if f['field_id'] == field_id), None)
    if not field:
        raise HTTPException(status_code=404, detail="Field not found")
    weather = demo_gen.generate_weather(lat=field['lat'], lon=field['lon'])
    return weather

@app.get("/soil/{field_id}")
async def get_soil(field_id: str) -> Dict[str, Any]:
    """Get soil sensor data"""
    soil = demo_gen.generate_soil(field_id)
    return soil

@app.post("/advisory")
async def create_advisory(request: AdvisoryRequest) -> Dict[str, Any]:
    """
    Generate comprehensive advisory for a field.

    Combines all modalities: imagery, irrigation, acoustics.
    """
    logger.info(f"Generating advisory for {request.field_id}")

    try:
        # Get field info
        fields = demo_gen.generate_field_data()
        field = next((f for f in fields if f['field_id'] == request.field_id), None)
        if not field:
            raise HTTPException(status_code=404, detail="Field not found")

        # Get sensor data
        weather = demo_gen.generate_weather(field['lat'], field['lon'])
        soil = demo_gen.generate_soil(request.field_id)

        # Run all modality encoders
        disease_result = image_encoder.predict(
            image_path=request.image_path,
            field_id=request.field_id,
        )

        irrigation_result = irrigation_model.predict(
            field_id=request.field_id,
            weather=weather,
            soil=soil,
            crop=field['crop'],
            stage=field['stage'],
            field_area_m2=field['area_m2'],
        )

        acoustic_result = acoustic_encoder.predict(
            audio_path=request.audio_path,
            field_id=request.field_id,
        )

        # Fuse signals
        signals = {
            'disease': disease_result.get('disease_prob', 0.0),
            'irrigation': 1.0 if irrigation_result.get('liters', 0) > 0 else 0.0,
            'acoustic': acoustic_result.get('stress_prob', 0.0),
        }
        fused_score = fusion_engine.fuse(signals)

        # Generate advisory
        advisory = advisory_engine.generate(
            field_id=request.field_id,
            disease_result=disease_result,
            irrigation_result=irrigation_result,
            acoustic_result=acoustic_result,
            fused_score=fused_score,
        )

        # Add modality details
        advisory['modality_details'] = {
            'disease': disease_result,
            'irrigation': irrigation_result,
            'acoustic': acoustic_result,
        }

        logger.info(
            f"Advisory generated: priority={advisory['priority']}, score={fused_score}"
        )
        return advisory

    except HTTPException:
        # Re-raise HTTPExceptions as-is
        raise
    except Exception as e:
        logger.error(f"Error generating advisory: {e}")
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/advisories/{field_id}")
async def get_advisories(field_id: str, limit: int = 10) -> Dict[str, Any]:
    """Get advisory history (mock for demo)"""
    # In production, would fetch from database
    return {
        "field_id": field_id,
        "advisories": [],
        "message": "History tracking not implemented in demo",
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        "server:app",
        host=config.host,
        port=config.port,
        reload=True,
    )
