class Weather {
  const Weather({
    required this.temperature,
    required this.windSpeed,
    required this.weatherCode,
    required this.time,
  });

  final double temperature;
  final double windSpeed;
  final int weatherCode;
  final String time;

  factory Weather.fromJson(Map<String, dynamic> json) {
    final currentWeather = json['current_weather'];

    if (currentWeather is! Map<String, dynamic>) {
      throw const FormatException('La resposta no conté current_weather.');
    }

    return Weather(
      temperature: _asDouble(currentWeather['temperature']),
      windSpeed: _asDouble(currentWeather['windspeed']),
      weatherCode: _asInt(currentWeather['weathercode']),
      time: currentWeather['time']?.toString() ?? 'Hora no disponible',
    );
  }

  String get conditionDescription {
    if (weatherCode == 0) {
      return 'Cel clar';
    }
    if (weatherCode == 1 || weatherCode == 2 || weatherCode == 3) {
      return 'Parcialment ennuvolat';
    }
    if (weatherCode == 45 || weatherCode == 48) {
      return 'Boira';
    }
    if (weatherCode >= 51 && weatherCode <= 67) {
      return 'Pluja feble o moderada';
    }
    if (weatherCode >= 71 && weatherCode <= 77) {
      return 'Neu';
    }
    if (weatherCode >= 80 && weatherCode <= 82) {
      return 'Ruixats';
    }
    if (weatherCode == 95 || weatherCode == 96 || weatherCode == 99) {
      return 'Tempesta';
    }
    return 'Condició desconeguda';
  }

  static double _asDouble(dynamic value) {
    if (value is double) {
      return value;
    }
    if (value is int) {
      return value.toDouble();
    }
    if (value is num) {
      return value.toDouble();
    }
    final parsed = double.tryParse(value?.toString() ?? '');
    if (parsed == null) {
      throw const FormatException('Valor decimal no vàlid.');
    }
    return parsed;
  }

  static int _asInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    final parsed = int.tryParse(value?.toString() ?? '');
    if (parsed == null) {
      throw const FormatException('Valor enter no vàlid.');
    }
    return parsed;
  }
}
