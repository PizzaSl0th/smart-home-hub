class WeatherData {
  final double temperature;
  final double windSpeed;
  final double windDirection;
  final double precipitation;
  final String symbolCode;
  final DateTime updatedAt;

  const WeatherData({
    required this.temperature,
    required this.windSpeed,
    required this.windDirection,
    required this.precipitation,
    required this.symbolCode,
    required this.updatedAt,
  });

  factory WeatherData.fromJson(Map<String, dynamic> j) => WeatherData(
        temperature: (j['temperature'] as num).toDouble(),
        windSpeed: (j['wind_speed'] as num).toDouble(),
        windDirection: (j['wind_direction'] as num).toDouble(),
        precipitation: (j['precipitation'] as num).toDouble(),
        symbolCode: j['symbol_code'],
        updatedAt: DateTime.parse(j['updated_at']),
      );

  /// Human-readable weather description from the yr.no symbol code.
  String get description {
    final code = symbolCode.split('_').first;
    return _descriptions[code] ?? symbolCode;
  }

  /// Emoji icon for the current condition.
  String get emoji {
    if (symbolCode.contains('clearsky')) return '☀️';
    if (symbolCode.contains('fair')) return '🌤️';
    if (symbolCode.contains('partlycloudy')) return '⛅';
    if (symbolCode.contains('cloudy')) return '☁️';
    if (symbolCode.contains('fog')) return '🌫️';
    if (symbolCode.contains('snow')) return '❄️';
    if (symbolCode.contains('sleet')) return '🌨️';
    if (symbolCode.contains('rain')) return '🌧️';
    if (symbolCode.contains('thunder')) return '⛈️';
    return '🌡️';
  }

  static const _descriptions = {
    'clearsky': 'Clear sky',
    'fair': 'Fair',
    'partlycloudy': 'Partly cloudy',
    'cloudy': 'Cloudy',
    'fog': 'Fog',
    'lightrain': 'Light rain',
    'rain': 'Rain',
    'heavyrain': 'Heavy rain',
    'lightsnow': 'Light snow',
    'snow': 'Snow',
    'sleet': 'Sleet',
    'thunder': 'Thunder',
  };
}
