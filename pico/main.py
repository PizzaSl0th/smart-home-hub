"""
Raspberry Pi Pico 2 W — Plant Moisture Monitor
Reads the HR202L moisture sensor and publishes to MQTT, then sleeps.

Power budget at 15-minute interval:
  Active ~10s: ~100mA × (10/3600)h = 0.28 mAh
  Sleep ~890s:  ~0.4mA × (890/3600)h = 0.099 mAh
  Per cycle: ~0.38 mAh → ~36 mAh/day → ~55 days on 2000 mAh battery

Hardware:
  HR202L sensor → GP26 (ADC0) + 10kΩ pull-down to GND
  (See config.py for calibration instructions)
"""

import time
import machine
import network
import ssl
import sys

from config import (
    WIFI_SSID, WIFI_PASSWORD,
    MQTT_BROKER, MQTT_PORT, MQTT_USERNAME, MQTT_PASSWORD,
    DEVICE_ID,
    MOISTURE_ADC_PIN, ADC_DRY, ADC_WET,
    SLEEP_MS, READINGS_TO_AVERAGE, WIFI_TIMEOUT_S,
)

# MicroPython's built-in MQTT client (no extra library needed)
from umqtt.simple import MQTTClient


def read_moisture_percent() -> float:
    """
    Read the HR202L sensor and return moisture as 0–100%.
    Takes several readings and averages them to reduce noise.
    """
    adc = machine.ADC(MOISTURE_ADC_PIN)

    readings = []
    for _ in range(READINGS_TO_AVERAGE):
        readings.append(adc.read_u16())
        time.sleep_ms(50)

    raw = sum(readings) / len(readings)

    # Map ADC range to 0–100% (clamp to valid range)
    moisture = (raw - ADC_DRY) / (ADC_WET - ADC_DRY) * 100.0
    return max(0.0, min(100.0, moisture))


def connect_wifi() -> bool:
    """Connect to WiFi. Returns True on success."""
    wlan = network.WLAN(network.STA_IF)
    wlan.active(True)

    if wlan.isconnected():
        return True

    print(f"Connecting to WiFi '{WIFI_SSID}'...")
    wlan.connect(WIFI_SSID, WIFI_PASSWORD)

    deadline = time.time() + WIFI_TIMEOUT_S
    while not wlan.isconnected():
        if time.time() > deadline:
            print("WiFi timeout")
            return False
        time.sleep_ms(200)

    print(f"WiFi connected: {wlan.ifconfig()[0]}")
    return True


def publish_reading(moisture: float):
    """Publish sensor reading to MQTT broker over TLS."""
    client_id = f"pico-{DEVICE_ID[:8]}"

    # TLS context — HiveMQ Cloud requires TLS on port 8883
    ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_CLIENT)
    ctx.verify_mode = ssl.CERT_NONE  # Skip cert verification on MicroPython

    client = MQTTClient(
        client_id=client_id,
        server=MQTT_BROKER,
        port=MQTT_PORT,
        user=MQTT_USERNAME,
        password=MQTT_PASSWORD,
        ssl=ctx,
        keepalive=30,
    )

    topic_moisture = f"home/{DEVICE_ID}/sensor/moisture"
    topic_status   = f"home/{DEVICE_ID}/status"

    client.connect()
    client.publish(topic_status,   b"online",                        retain=True)
    client.publish(topic_moisture, f"{moisture:.1f}".encode("utf-8"), retain=False)
    client.disconnect()

    print(f"Published: moisture={moisture:.1f}%")


def go_to_sleep():
    """Enter deep sleep to save battery."""
    print(f"Sleeping for {SLEEP_MS // 1000}s...")
    # Turn off WiFi before sleeping to save power
    wlan = network.WLAN(network.STA_IF)
    wlan.active(False)
    machine.deepsleep(SLEEP_MS)


# ─── Main ─────────────────────────────────────────────────────────────────────

def main():
    led = machine.Pin("LED", machine.Pin.OUT)
    led.on()  # Indicate active

    try:
        moisture = read_moisture_percent()
        print(f"Moisture: {moisture:.1f}%")

        if not connect_wifi():
            print("Could not connect to WiFi — going back to sleep")
            led.off()
            go_to_sleep()
            return

        publish_reading(moisture)

    except Exception as e:
        # Log the error; a future improvement would be to store it in flash
        print(f"Error: {e}")
        sys.print_exception(e)

    finally:
        led.off()

    go_to_sleep()


main()
