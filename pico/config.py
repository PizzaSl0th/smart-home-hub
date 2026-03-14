# ─── Pico 2 W Plant Monitor Configuration ────────────────────────────────────
# Edit these values before flashing to the Pico.

# WiFi credentials
WIFI_SSID     = "YourWiFiName"
WIFI_PASSWORD = "YourWiFiPassword"

# HiveMQ Cloud MQTT broker
# Found in: HiveMQ Cloud → your cluster → Connection Settings
MQTT_BROKER   = "your-cluster.s1.eu.hivemq.cloud"
MQTT_PORT     = 8883           # TLS port
MQTT_USERNAME = "your-hivemq-username"
MQTT_PASSWORD = "your-hivemq-password"

# Device identity — must match the UUID in your database devices table
# Get this after creating the device via the app or API
DEVICE_ID = "paste-your-device-uuid-here"

# ─── Sensor wiring ────────────────────────────────────────────────────────────
# HR202L moisture sensor connected to:
#   - One leg → 3.3V
#   - Other leg → GP26 (ADC0) + 10kΩ pull-down resistor to GND
# This forms a voltage divider: dry soil = low voltage, wet soil = high voltage
MOISTURE_ADC_PIN = 26

# Calibration (run calibrate.py to find your sensor's range)
# Raw ADC values (0–65535) at completely dry vs submerged
ADC_DRY = 15000    # Adjust: read ADC when sensor is in dry air
ADC_WET = 52000    # Adjust: read ADC when sensor is in water

# ─── Power & timing ───────────────────────────────────────────────────────────
# How long to sleep between readings (milliseconds)
# 900_000 = 15 minutes  →  ~35 mAh/day  →  ~57 days on 2000 mAh battery
SLEEP_MS = 900_000

# How many readings to average before publishing (reduces noise)
READINGS_TO_AVERAGE = 5

# How long to wait for WiFi connection before giving up (seconds)
WIFI_TIMEOUT_S = 20

# How long to wait for MQTT connection before giving up (seconds)
MQTT_TIMEOUT_S = 10
