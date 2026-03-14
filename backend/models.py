from pydantic import BaseModel
from datetime import datetime
from typing import Any
import uuid


# --- Auth ---

class LoginRequest(BaseModel):
    password: str

class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"


# --- Devices ---

class DeviceCreate(BaseModel):
    name: str
    type: str
    location: str | None = None
    config: dict[str, Any] = {}

class Device(BaseModel):
    id: uuid.UUID
    name: str
    type: str
    location: str | None
    config: dict[str, Any]
    last_seen: datetime | None
    created_at: datetime


# --- Sensor Readings ---

class SensorReadingCreate(BaseModel):
    device_id: uuid.UUID
    sensor_type: str  # 'moisture', 'temperature', 'light'
    value: float
    unit: str | None = None

class SensorReading(BaseModel):
    id: int
    device_id: uuid.UUID
    sensor_type: str
    value: float
    unit: str | None
    recorded_at: datetime

class ChartDataPoint(BaseModel):
    timestamp: datetime
    value: float

class SensorChart(BaseModel):
    device_id: uuid.UUID
    sensor_type: str
    unit: str | None
    data: list[ChartDataPoint]


# --- Weather (yr.no) ---

class WeatherData(BaseModel):
    temperature: float          # Celsius
    wind_speed: float           # m/s
    wind_direction: float       # degrees
    precipitation: float        # mm/h
    symbol_code: str            # e.g. "clearsky_day", "rain"
    updated_at: datetime


# --- Transit (Entur/Ruter) ---

class Departure(BaseModel):
    line_code: str              # e.g. "31", "T1"
    transport_mode: str         # 'bus', 'tram', 'metro', 'rail'
    destination: str
    expected_departure: datetime
    aimed_departure: datetime
    is_realtime: bool

class StopDepartures(BaseModel):
    stop_id: str
    stop_name: str
    departures: list[Departure]


# --- Home Assistant ---

class HAEntity(BaseModel):
    entity_id: str
    friendly_name: str | None
    state: str
    attributes: dict[str, Any]
    last_updated: datetime


# --- Notifications ---

class NotificationRuleCreate(BaseModel):
    device_id: uuid.UUID
    sensor_type: str
    condition: str      # 'below' or 'above'
    threshold: float
    message: str

class NotificationRule(BaseModel):
    id: uuid.UUID
    device_id: uuid.UUID
    sensor_type: str
    condition: str
    threshold: float
    message: str
    enabled: bool
