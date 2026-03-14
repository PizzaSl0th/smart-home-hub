"""
MQTT Bridge — subscribes to all device topics and writes readings to the database.

Topic structure published by devices:
  home/{device_id}/sensor/moisture      → float value (0–100 %)
  home/{device_id}/sensor/temperature   → float value (°C)
  home/{device_id}/sensor/light         → float value (lux)
  home/{device_id}/status               → "online" | "offline"

The bridge runs as a background asyncio task alongside FastAPI.
"""

import asyncio
import json
import logging
import ssl
from datetime import datetime, timezone

import aiomqtt

from config import get_settings
from database import get_conn

logger = logging.getLogger(__name__)

SENSOR_UNITS = {
    "moisture":    "%",
    "temperature": "°C",
    "light":       "lux",
    "humidity":    "%",
}


async def _handle_message(topic: str, payload: str):
    """Parse a single MQTT message and write it to the database."""
    parts = topic.split("/")
    # Expected: home / {device_id} / sensor / {sensor_type}
    if len(parts) == 4 and parts[0] == "home" and parts[2] == "sensor":
        device_id = parts[1]
        sensor_type = parts[3]
        try:
            value = float(payload)
        except ValueError:
            logger.warning("Non-numeric payload on %s: %s", topic, payload)
            return

        unit = SENSOR_UNITS.get(sensor_type)
        async with get_conn() as conn:
            # Update last_seen on the device
            await conn.execute(
                "UPDATE devices SET last_seen = $1 WHERE id = $2",
                datetime.now(timezone.utc),
                device_id,
            )
            # Insert the reading
            await conn.execute(
                """
                INSERT INTO sensor_readings (device_id, sensor_type, value, unit)
                VALUES ($1, $2, $3, $4)
                """,
                device_id,
                sensor_type,
                value,
                unit,
            )
            logger.debug("Saved %s=%s for device %s", sensor_type, value, device_id)

            # Check notification rules
            await _check_notifications(conn, device_id, sensor_type, value)

    elif len(parts) == 3 and parts[2] == "status":
        device_id = parts[1]
        async with get_conn() as conn:
            await conn.execute(
                "UPDATE devices SET last_seen = $1 WHERE id = $2",
                datetime.now(timezone.utc),
                device_id,
            )


async def _check_notifications(conn, device_id: str, sensor_type: str, value: float):
    """Trigger notifications if any rules are breached."""
    rules = await conn.fetch(
        """
        SELECT id, condition, threshold, message
        FROM notification_rules
        WHERE device_id = $1 AND sensor_type = $2 AND enabled = TRUE
        """,
        device_id,
        sensor_type,
    )
    for rule in rules:
        triggered = (
            (rule["condition"] == "below" and value < rule["threshold"])
            or (rule["condition"] == "above" and value > rule["threshold"])
        )
        if triggered:
            logger.info(
                "NOTIFICATION: device=%s sensor=%s value=%s → %s",
                device_id, sensor_type, value, rule["message"],
            )
            # TODO: integrate FCM push notifications here when ready


async def run_mqtt_bridge():
    """
    Main MQTT bridge loop. Reconnects automatically if the connection drops.
    Run as a background asyncio task.
    """
    settings = get_settings()

    if not settings.mqtt_broker:
        logger.warning("MQTT broker not configured — bridge disabled")
        return

    tls_context = ssl.create_default_context()

    while True:
        try:
            logger.info("Connecting to MQTT broker %s:%s", settings.mqtt_broker, settings.mqtt_port)
            async with aiomqtt.Client(
                hostname=settings.mqtt_broker,
                port=settings.mqtt_port,
                username=settings.mqtt_username,
                password=settings.mqtt_password,
                tls_context=tls_context,
            ) as client:
                # Subscribe to all device sensor topics
                await client.subscribe("home/+/sensor/+")
                await client.subscribe("home/+/status")
                logger.info("MQTT bridge connected and subscribed")

                async for message in client.messages:
                    topic = str(message.topic)
                    payload = message.payload.decode("utf-8", errors="ignore")
                    try:
                        await _handle_message(topic, payload)
                    except Exception as e:
                        logger.error("Error handling message on %s: %s", topic, e)

        except aiomqtt.MqttError as e:
            logger.error("MQTT connection lost: %s — reconnecting in 10s", e)
            await asyncio.sleep(10)
        except Exception as e:
            logger.error("Unexpected MQTT bridge error: %s — reconnecting in 30s", e)
            await asyncio.sleep(30)
