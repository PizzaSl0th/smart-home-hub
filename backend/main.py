import asyncio
import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI, Request, HTTPException
from fastapi.middleware.cors import CORSMiddleware

import database
import mqtt_bridge
from routers import auth, devices, sensors, weather, transit, home_assistant

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

_mqtt_task: asyncio.Task | None = None


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Startup and shutdown logic."""
    global _mqtt_task
    await database.init_db()
    logger.info("Database connected")

    _mqtt_task = asyncio.create_task(mqtt_bridge.run_mqtt_bridge())
    logger.info("MQTT bridge started")

    yield  # App is running

    if _mqtt_task:
        _mqtt_task.cancel()
    await database.close_db()
    logger.info("Shutdown complete")


app = FastAPI(
    title="Smart Home Hub API",
    version="1.0.0",
    lifespan=lifespan,
)

# Allow requests from the Flutter web app and any local dev server
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],   # Tighten this when you add real authentication
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── Auth middleware ─────────────────────────────────────────────────────────────
# All routes except /auth/login and /health require a valid JWT in the
# Authorization: Bearer <token> header.

from routers.auth import verify_token

PUBLIC_PATHS = {"/auth/login", "/health", "/docs", "/openapi.json", "/redoc"}

@app.middleware("http")
async def require_auth(request: Request, call_next):
    if request.url.path in PUBLIC_PATHS or request.url.path.startswith("/docs"):
        return await call_next(request)

    token = request.headers.get("Authorization", "").removeprefix("Bearer ").strip()
    if not token or not verify_token(token):
        raise HTTPException(status_code=401, detail="Unauthorized")

    return await call_next(request)


# ── Routers ────────────────────────────────────────────────────────────────────
app.include_router(auth.router)
app.include_router(devices.router)
app.include_router(sensors.router)
app.include_router(weather.router)
app.include_router(transit.router)
app.include_router(home_assistant.router)


@app.get("/health")
async def health():
    return {"status": "ok"}
