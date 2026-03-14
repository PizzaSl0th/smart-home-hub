# Smart Home Hub

A personal smart home hub with an Android/Web app, Python backend, and MicroPython firmware for IoT devices.

## Project Structure

```
smart-home-hub/
├── backend/        Python FastAPI backend (hosted on Railway)
├── frontend/       Flutter app (Android + Web from one codebase)
├── pico/           MicroPython firmware for Raspberry Pi Pico 2 W
├── database/       PostgreSQL schema
└── docker-compose.yml  Future local server setup
```

---

## 1. Backend Setup

### Free cloud hosting (Railway)

1. Create a free account at [railway.app](https://railway.app)
2. Create a new project → **Deploy from GitHub repo** (push this folder first)
3. Set environment variables from `.env.example` (see below)
4. Railway auto-detects the `Procfile` and deploys

### Environment variables to set in Railway:

| Variable | Where to get it |
|---|---|
| `DATABASE_URL` | Supabase → Settings → Database → URI |
| `MQTT_BROKER` | HiveMQ Cloud → cluster hostname |
| `MQTT_USERNAME` / `MQTT_PASSWORD` | HiveMQ Cloud → Credentials |
| `HOME_ASSISTANT_URL` | Your HA instance URL |
| `HOME_ASSISTANT_TOKEN` | HA → Profile → Long-Lived Access Tokens |
| `APP_PASSWORD` | Set to `Digguspus` (or change it) |
| `JWT_SECRET` | Any long random string |
| `TRANSIT_STOP_IDS` | See below for finding Oslo stop IDs |

### Database (Supabase)

1. Create a free project at [supabase.com](https://supabase.com)
2. Go to **SQL Editor** and run the contents of `database/schema.sql`
3. Copy the **Connection String (URI)** from Settings → Database

### MQTT Broker (HiveMQ Cloud)

1. Create a free cluster at [hivemq.com/mqtt-cloud-broker](https://www.hivemq.com/mqtt-cloud-broker/)
2. Create credentials (username + password)
3. Note the cluster hostname (e.g. `abc123.s1.eu.hivemq.cloud`)

### Finding Ruter bus stop IDs (Oslo)

Visit [stoppested.entur.org](https://stoppested.entur.org/) and search for your stop.
The ID looks like `NSR:StopPlace:6013`. Add multiple stops comma-separated in `TRANSIT_STOP_IDS`.

---

## 2. Flutter App Setup

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x or later)
- Android Studio (for Android) or Chrome (for web)

### Configure the backend URL

Edit `frontend/lib/config/app_config.dart`:
```dart
static const String backendUrl = 'https://your-app.railway.app';
```

### Run

```bash
cd frontend
flutter pub get

# Android (with device connected or emulator running)
flutter run

# Web
flutter run -d chrome

# Build APK
flutter build apk --release
```

---

## 3. Pico 2 W Setup

### Prerequisites
- [Thonny IDE](https://thonny.org/) (easiest for MicroPython)
- MicroPython firmware for Pico 2 W from [micropython.org](https://micropython.org/download/RPI_PICO2_W/)

### Wiring

```
HR202L sensor:
  Pin 1 → 3.3V (Pico pin 36)
  Pin 2 → GP26 (ADC0, Pico pin 31)
         └── 10kΩ resistor → GND (Pico pin 38)
```

### Calibration

1. Flash `calibrate.py` as `main.py` on the Pico
2. Open Thonny serial console
3. Note ADC values for dry air and water
4. Update `ADC_DRY` and `ADC_WET` in `config.py`

### Deploy

1. Edit `config.py` with your WiFi, MQTT, and device credentials
2. Create the device in the app or via the API (POST `/devices/`)
3. Copy the returned device UUID into `config.py` as `DEVICE_ID`
4. Flash `config.py` and `main.py` to the Pico using Thonny

### First MQTT message

The Pico will publish to:
- `home/{DEVICE_ID}/sensor/moisture` — moisture percentage
- `home/{DEVICE_ID}/status` — `online` (retained)

---

## 4. Home Assistant

1. Install Home Assistant OS or supervised on a Raspberry Pi
2. Add your Deltaco lights through the Google Home or Tuya integration
3. Create a Long-Lived Access Token (Profile → scroll to bottom)
4. Set `HOME_ASSISTANT_URL` and `HOME_ASSISTANT_TOKEN` in Railway

For remote access (outside home), use [Nabu Casa](https://www.nabucasa.com/) (~5$/month)
or set up a reverse proxy (nginx + Cloudflare Tunnel — free).

---

## Future Roadmap

- [ ] Push notifications (Firebase Cloud Messaging)
- [ ] Control Google Home / Deltaco lights from the app
- [ ] Add more sensors: temperature (DS18B20), light (BH1750)
- [ ] ESP32-S3 wireless plant modules
- [ ] Automatic watering via relay
- [ ] Smart mirror project
- [ ] Migrate backend to local server with Docker Compose
- [ ] Long-term compressed sensor storage
