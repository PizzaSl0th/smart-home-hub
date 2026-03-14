import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../models/device.dart';
import '../models/sensor_reading.dart';
import '../models/weather.dart';
import '../models/transit.dart';
import '../models/home_assistant.dart';

class ApiService {
  late final Dio _dio;

  ApiService({String? token}) {
    _dio = Dio(BaseOptions(
      baseUrl: AppConfig.backendUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ));

    if (token != null) {
      setToken(token);
    }
  }

  void setToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  // ── Auth ───────────────────────────────────────────────────────────────────

  Future<String> login(String password) async {
    final resp = await _dio.post('/auth/login', data: {'password': password});
    return resp.data['access_token'] as String;
  }

  // ── Devices ────────────────────────────────────────────────────────────────

  Future<List<Device>> getDevices() async {
    final resp = await _dio.get('/devices/');
    return (resp.data as List).map((d) => Device.fromJson(d)).toList();
  }

  Future<Device> createDevice({
    required String name,
    required String type,
    String? location,
    Map<String, dynamic>? config,
  }) async {
    final resp = await _dio.post('/devices/', data: {
      'name': name,
      'type': type,
      if (location != null) 'location': location,
      'config': config ?? {},
    });
    return Device.fromJson(resp.data);
  }

  Future<void> deleteDevice(String deviceId) async {
    await _dio.delete('/devices/$deviceId');
  }

  // ── Sensors ────────────────────────────────────────────────────────────────

  Future<List<SensorReading>> getLatestReadings(String deviceId) async {
    final resp = await _dio.get('/sensors/latest/$deviceId');
    return (resp.data as List).map((r) => SensorReading.fromJson(r)).toList();
  }

  Future<SensorChart> getSensorChart(
    String deviceId,
    String sensorType, {
    int days = AppConfig.defaultChartDays,
  }) async {
    final resp = await _dio.get(
      '/sensors/chart/$deviceId/$sensorType',
      queryParameters: {'days': days},
    );
    return SensorChart.fromJson(resp.data);
  }

  // ── Weather ────────────────────────────────────────────────────────────────

  Future<WeatherData> getWeather() async {
    final resp = await _dio.get('/weather/');
    return WeatherData.fromJson(resp.data);
  }

  // ── Transit ────────────────────────────────────────────────────────────────

  Future<List<StopDepartures>> getDepartures() async {
    final resp = await _dio.get('/transit/');
    return (resp.data as List).map((s) => StopDepartures.fromJson(s)).toList();
  }

  // ── Home Assistant ─────────────────────────────────────────────────────────

  Future<List<HAEntity>> getHAEntities({String? domain}) async {
    final resp = await _dio.get(
      '/home-assistant/entities',
      queryParameters: domain != null ? {'domain': domain} : null,
    );
    return (resp.data as List).map((e) => HAEntity.fromJson(e)).toList();
  }
}
