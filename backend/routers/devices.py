import uuid
from fastapi import APIRouter, HTTPException
from database import get_conn
from models import Device, DeviceCreate

router = APIRouter(prefix="/devices", tags=["devices"])


@router.get("/", response_model=list[Device])
async def list_devices():
    async with get_conn() as conn:
        rows = await conn.fetch(
            "SELECT id, name, type, location, config, last_seen, created_at FROM devices ORDER BY created_at"
        )
    return [dict(r) for r in rows]


@router.get("/{device_id}", response_model=Device)
async def get_device(device_id: uuid.UUID):
    async with get_conn() as conn:
        row = await conn.fetchrow(
            "SELECT id, name, type, location, config, last_seen, created_at FROM devices WHERE id = $1",
            device_id,
        )
    if not row:
        raise HTTPException(status_code=404, detail="Device not found")
    return dict(row)


@router.post("/", response_model=Device, status_code=201)
async def create_device(body: DeviceCreate):
    async with get_conn() as conn:
        row = await conn.fetchrow(
            """
            INSERT INTO devices (name, type, location, config)
            VALUES ($1, $2, $3, $4)
            RETURNING id, name, type, location, config, last_seen, created_at
            """,
            body.name, body.type, body.location, body.config,
        )
    return dict(row)


@router.patch("/{device_id}", response_model=Device)
async def update_device(device_id: uuid.UUID, body: DeviceCreate):
    async with get_conn() as conn:
        row = await conn.fetchrow(
            """
            UPDATE devices SET name=$1, type=$2, location=$3, config=$4
            WHERE id = $5
            RETURNING id, name, type, location, config, last_seen, created_at
            """,
            body.name, body.type, body.location, body.config, device_id,
        )
    if not row:
        raise HTTPException(status_code=404, detail="Device not found")
    return dict(row)


@router.delete("/{device_id}", status_code=204)
async def delete_device(device_id: uuid.UUID):
    async with get_conn() as conn:
        result = await conn.execute("DELETE FROM devices WHERE id = $1", device_id)
    if result == "DELETE 0":
        raise HTTPException(status_code=404, detail="Device not found")
