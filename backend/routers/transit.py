"""
Real-time transit departures via the Entur.io Journey Planner API (GraphQL).
Covers all of Norway including Ruter (Oslo), no API key required.
API docs: https://developer.entur.org/pages-journeyplanner-journeyplanner

To find stop place IDs for your bus stops, visit:
  https://stoppested.entur.org/   or   https://api.entur.io/geocoder/v1/autocomplete?text=YourStop
"""

from datetime import datetime, timezone
from fastapi import APIRouter, HTTPException
import httpx

from config import get_settings
from models import StopDepartures, Departure

router = APIRouter(prefix="/transit", tags=["transit"])

ENTUR_URL = "https://api.entur.io/journey-planner/v3/graphql"
ENTUR_CLIENT = "SmartHomeHub"

DEPARTURES_QUERY = """
query StopDepartures($stopId: String!, $count: Int!) {
  stopPlace(id: $stopId) {
    id
    name
    estimatedCalls(timeRange: 7200, numberOfDepartures: $count, omitNonBoarding: true) {
      expectedDepartureTime
      aimedDepartureTime
      realtime
      destinationDisplay { frontText }
      serviceJourney {
        line {
          publicCode
          transportMode
        }
      }
    }
  }
}
"""


async def _fetch_stop(client: httpx.AsyncClient, stop_id: str) -> StopDepartures:
    resp = await client.post(
        ENTUR_URL,
        json={"query": DEPARTURES_QUERY, "variables": {"stopId": stop_id, "count": 6}},
        headers={
            "ET-Client-Name": ENTUR_CLIENT,
            "Content-Type": "application/json",
        },
    )
    if resp.status_code != 200:
        raise HTTPException(status_code=502, detail=f"Entur API error: {resp.status_code}")

    data = resp.json()
    stop = data.get("data", {}).get("stopPlace")
    if not stop:
        return StopDepartures(stop_id=stop_id, stop_name=stop_id, departures=[])

    departures = []
    for call in stop.get("estimatedCalls", []):
        line = call["serviceJourney"]["line"]
        departures.append(
            Departure(
                line_code=line.get("publicCode", "?"),
                transport_mode=line.get("transportMode", "bus").lower(),
                destination=call["destinationDisplay"]["frontText"],
                expected_departure=datetime.fromisoformat(call["expectedDepartureTime"]),
                aimed_departure=datetime.fromisoformat(call["aimedDepartureTime"]),
                is_realtime=call["realtime"],
            )
        )

    return StopDepartures(
        stop_id=stop["id"],
        stop_name=stop["name"],
        departures=departures,
    )


@router.get("/", response_model=list[StopDepartures])
async def get_departures():
    settings = get_settings()
    stop_ids = [s.strip() for s in settings.transit_stop_ids.split(",") if s.strip()]

    async with httpx.AsyncClient(timeout=10) as client:
        results = []
        for stop_id in stop_ids:
            results.append(await _fetch_stop(client, stop_id))

    return results
