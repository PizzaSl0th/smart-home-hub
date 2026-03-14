"""
Home Assistant integration — read-only status for now.
Uses the HA REST API with a Long-Lived Access Token.

How to get your token:
  Home Assistant → Profile (bottom-left) → Long-Lived Access Tokens → Create Token

HA must be reachable from the backend server:
  - On local network: http://homeassistant.local:8123
  - Remote: use Nabu Casa (https://www.nabucasa.com/) or a reverse proxy
"""

from datetime import datetime, timezone
from fastapi import APIRouter, HTTPException
import httpx

from config import get_settings
from models import HAEntity

router = APIRouter(prefix="/home-assistant", tags=["home-assistant"])


def _ha_headers(token: str) -> dict:
    return {"Authorization": f"Bearer {token}", "Content-Type": "application/json"}


@router.get("/entities", response_model=list[HAEntity])
async def get_all_entities(domain: str | None = None):
    """
    List entities from Home Assistant.
    Optionally filter by domain: ?domain=light  ?domain=switch  ?domain=sensor
    """
    settings = get_settings()
    if not settings.home_assistant_token:
        raise HTTPException(status_code=503, detail="Home Assistant not configured")

    url = f"{settings.home_assistant_url}/api/states"
    async with httpx.AsyncClient(timeout=10, verify=False) as client:
        resp = await client.get(url, headers=_ha_headers(settings.home_assistant_token))

    if resp.status_code == 401:
        raise HTTPException(status_code=502, detail="Invalid Home Assistant token")
    if resp.status_code != 200:
        raise HTTPException(status_code=502, detail=f"Home Assistant error: {resp.status_code}")

    entities = []
    for item in resp.json():
        if domain and not item["entity_id"].startswith(f"{domain}."):
            continue
        entities.append(
            HAEntity(
                entity_id=item["entity_id"],
                friendly_name=item["attributes"].get("friendly_name"),
                state=item["state"],
                attributes=item["attributes"],
                last_updated=datetime.fromisoformat(
                    item["last_updated"].replace("Z", "+00:00")
                ),
            )
        )
    return entities


@router.get("/entities/{entity_id}", response_model=HAEntity)
async def get_entity(entity_id: str):
    """Get a single entity by ID (e.g. light.living_room)."""
    settings = get_settings()
    if not settings.home_assistant_token:
        raise HTTPException(status_code=503, detail="Home Assistant not configured")

    url = f"{settings.home_assistant_url}/api/states/{entity_id}"
    async with httpx.AsyncClient(timeout=10, verify=False) as client:
        resp = await client.get(url, headers=_ha_headers(settings.home_assistant_token))

    if resp.status_code == 404:
        raise HTTPException(status_code=404, detail="Entity not found")
    if resp.status_code != 200:
        raise HTTPException(status_code=502, detail=f"Home Assistant error: {resp.status_code}")

    item = resp.json()
    return HAEntity(
        entity_id=item["entity_id"],
        friendly_name=item["attributes"].get("friendly_name"),
        state=item["state"],
        attributes=item["attributes"],
        last_updated=datetime.fromisoformat(item["last_updated"].replace("Z", "+00:00")),
    )


# ─── Future: control endpoints (uncomment when ready) ─────────────────────────
# @router.post("/entities/{entity_id}/turn_on")
# async def turn_on(entity_id: str): ...
#
# @router.post("/entities/{entity_id}/turn_off")
# async def turn_off(entity_id: str): ...
