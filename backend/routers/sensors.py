import uuid
from datetime import datetime, timedelta, timezone
from fastapi import APIRouter, HTTPException, Query
from database import get_conn
from models import SensorReading, SensorChart, ChartDataPoint, SensorReadingCreate

router = APIRouter(prefix="/sensors", tags=["sensors"])


@router.get("/latest/{device_id}", response_model=list[SensorReading])
async def latest_readings(device_id: uuid.UUID):
    """Return the most recent reading of each sensor type for a device."""
    async with get_conn() as conn:
        rows = await conn.fetch(
            """
            SELECT DISTINCT ON (sensor_type)
                id, device_id, sensor_type, value, unit, recorded_at
            FROM sensor_readings
            WHERE device_id = $1
            ORDER BY sensor_type, recorded_at DESC
            """,
            device_id,
        )
    return [dict(r) for r in rows]


@router.get("/chart/{device_id}/{sensor_type}", response_model=SensorChart)
async def sensor_chart(
    device_id: uuid.UUID,
    sensor_type: str,
    days: int = Query(default=7, ge=1, le=31),
):
    """
    Return time-series data for charting.
    Automatically buckets data into hourly averages to keep response small.
    """
    since = datetime.now(timezone.utc) - timedelta(days=days)
    async with get_conn() as conn:
        # Hourly averages — keeps data points manageable (max 31*24 = 744 points)
        rows = await conn.fetch(
            """
            SELECT
                date_trunc('hour', recorded_at) AS timestamp,
                AVG(value)::float              AS value
            FROM sensor_readings
            WHERE device_id = $1
              AND sensor_type = $2
              AND recorded_at >= $3
            GROUP BY date_trunc('hour', recorded_at)
            ORDER BY timestamp
            """,
            device_id, sensor_type, since,
        )
        # Get unit from the most recent reading
        unit_row = await conn.fetchrow(
            "SELECT unit FROM sensor_readings WHERE device_id=$1 AND sensor_type=$2 ORDER BY recorded_at DESC LIMIT 1",
            device_id, sensor_type,
        )

    if not rows:
        raise HTTPException(status_code=404, detail="No data found")

    return SensorChart(
        device_id=device_id,
        sensor_type=sensor_type,
        unit=unit_row["unit"] if unit_row else None,
        data=[ChartDataPoint(timestamp=r["timestamp"], value=r["value"]) for r in rows],
    )


@router.post("/", response_model=SensorReading, status_code=201)
async def post_reading(body: SensorReadingCreate):
    """Manual POST endpoint for devices that use HTTP instead of MQTT."""
    async with get_conn() as conn:
        row = await conn.fetchrow(
            """
            INSERT INTO sensor_readings (device_id, sensor_type, value, unit)
            VALUES ($1, $2, $3, $4)
            RETURNING id, device_id, sensor_type, value, unit, recorded_at
            """,
            body.device_id, body.sensor_type, body.value, body.unit,
        )
        await conn.execute(
            "UPDATE devices SET last_seen = NOW() WHERE id = $1",
            body.device_id,
        )
    return dict(row)
