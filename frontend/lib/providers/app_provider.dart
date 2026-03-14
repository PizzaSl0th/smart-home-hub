import 'package:flutter/foundation.dart';
import '../models/device.dart';
import '../models/sensor_reading.dart';
import '../models/weather.dart';
import '../models/transit.dart';
import '../models/home_assistant.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

enum LoadState { idle, loading, error }

class AppProvider extends ChangeNotifier {
  final _auth = AuthService();
  ApiService? _api;

  // Auth
  bool _loggedIn = false;
  String? _authError;
  bool get loggedIn => _loggedIn;
  String? get authError => _authError;

  // Data
  List<Device> devices = [];
  WeatherData? weather;
  List<StopDepartures> transit = [];
  List<HAEntity> haEntities = [];

  // Per-device latest readings cache: deviceId → list of readings
  final Map<String, List<SensorReading>> latestReadings = {};

  LoadState dashboardState = LoadState.idle;
  String? dashboardError;

  // ── Auth ────────────────────────────────────────────────────────────────────

  Future<void> tryAutoLogin() async {
    final token = await _auth.getSavedToken();
    if (token != null) {
      _api = ApiService(token: token);
      _loggedIn = true;
      notifyListeners();
      await refreshDashboard();
    }
  }

  Future<bool> login(String password) async {
    _authError = null;
    try {
      _api = ApiService();
      final token = await _api!.login(password);
      _api!.setToken(token);
      await _auth.saveToken(token);
      _loggedIn = true;
      notifyListeners();
      await refreshDashboard();
      return true;
    } catch (e) {
      _authError = 'Wrong password';
      _api = null;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _auth.clearToken();
    _loggedIn = false;
    _api = null;
    devices = [];
    weather = null;
    transit = [];
    haEntities = [];
    latestReadings.clear();
    notifyListeners();
  }

  // ── Dashboard ───────────────────────────────────────────────────────────────

  Future<void> refreshDashboard() async {
    if (_api == null) return;
    dashboardState = LoadState.loading;
    dashboardError = null;
    notifyListeners();

    try {
      // Fetch all data in parallel
      final results = await Future.wait([
        _api!.getDevices(),
        _api!.getWeather(),
        _api!.getDepartures(),
        _api!.getHAEntities(domain: 'light').catchError((_) => <HAEntity>[]),
      ]);

      devices    = results[0] as List<Device>;
      weather    = results[1] as WeatherData;
      transit    = results[2] as List<StopDepartures>;
      haEntities = results[3] as List<HAEntity>;

      // Fetch latest readings for each device
      for (final device in devices) {
        latestReadings[device.id] = await _api!.getLatestReadings(device.id);
      }

      dashboardState = LoadState.idle;
    } catch (e) {
      dashboardState = LoadState.error;
      dashboardError = e.toString();
    }
    notifyListeners();
  }

  // ── Charts ──────────────────────────────────────────────────────────────────

  Future<SensorChart?> getChart(String deviceId, String sensorType, {int days = 7}) async {
    if (_api == null) return null;
    try {
      return await _api!.getSensorChart(deviceId, sensorType, days: days);
    } catch (_) {
      return null;
    }
  }

  // ── Devices ─────────────────────────────────────────────────────────────────

  Future<void> addDevice(String name, String type, {String? location}) async {
    if (_api == null) return;
    final device = await _api!.createDevice(name: name, type: type, location: location);
    devices = [...devices, device];
    notifyListeners();
  }

  Future<void> removeDevice(String deviceId) async {
    if (_api == null) return;
    await _api!.deleteDevice(deviceId);
    devices = devices.where((d) => d.id != deviceId).toList();
    latestReadings.remove(deviceId);
    notifyListeners();
  }
}
