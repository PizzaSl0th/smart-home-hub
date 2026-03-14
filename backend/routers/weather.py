"""
Weather data from the Norwegian Meteorological Institute (MET Norway / yr.no).
API docs: https://api.met.no/weatherapi/locationforecast/2.0/
Free to use — requires a descriptive User-Agent header.
"""

from datetime import datetime, timezone
from fastapi import APIRouter, HTTPException
import httpx

from config import get_settings
from models import WeatherData

router = APIRouter(prefix="/weather", tags=["weather"])

MET_URL = "https://api.met.no/weatherapi/locationforecast/2.0/compact"
# MET Norway requires a contact User-Agent (see their TOS)
USER_AGENT = "SmartHomeHub/1.0 github.com/your-username/smart-home-hub"


@router.get("/", response_model=WeatherData)
async def get_weather():
    settings = get_settings()
    params = {"lat": round(settings.latitude, 4), "lon": round(settings.longitude, 4)}

    async with httpx.AsyncClient(timeout=10) as client:
        resp = await client.get(MET_URL, params=params, headers={"User-Agent": USER_AGENT})

    if resp.status_code != 200:
        raise HTTPException(status_code=502, detail=f"MET Norway API error: {resp.status_code}")

    data = resp.json()
    try:
        timeseries = data["properties"]["timeseries"][0]
        instant = timeseries["data"]["instant"]["details"]
        next_1h = timeseries["data"].get("next_1_hours", {})
        symbol_code = next_1h.get("summary", {}).get("symbol_code", "cloudy")
        precip = next_1h.get("details", {}).get("precipitation_amount", 0.0)
    except (KeyError, IndexError) as e:
        raise HTTPException(status_code=502, detail=f"Unexpected MET Norway response: {e}")

    return WeatherData(
        temperature=instant.get("air_temperature", 0.0),
        wind_speed=instant.get("wind_speed", 0.0),
        wind_direction=instant.get("wind_from_direction", 0.0),
        precipitation=precip,
        symbol_code=symbol_code,
        updated_at=datetime.now(timezone.utc),
    )
