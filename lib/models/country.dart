class Country {
  const Country({
    required this.commonName,
    required this.officialName,
    required this.capital,
    required this.region,
    required this.subregion,
    required this.population,
    required this.flagPngUrl,
    required this.latitude,
    required this.longitude,
  });

  final String commonName;
  final String officialName;
  final String capital;
  final String region;
  final String subregion;
  final int population;
  final String flagPngUrl;
  final double latitude;
  final double longitude;

  factory Country.fromJson(Map<String, dynamic> json) {
    final name = _asMap(json['name']);
    final flags = _asMap(json['flags']);

    final capitalList = _asList(json['capital']);
    final capital = capitalList.isNotEmpty
        ? capitalList.first.toString()
        : 'Capital no disponible';

    final capitalInfo = _asMap(json['capitalInfo']);
    final capitalLatLng = _asList(capitalInfo['latlng']);

    final countryLatLng = _asList(json['latlng']);
    final selectedLatLng =
        capitalLatLng.length >= 2 ? capitalLatLng : countryLatLng;

    if (selectedLatLng.length < 2) {
      throw const FormatException('No hi ha coordenades disponibles.');
    }

    return Country(
      commonName: _asString(name['common'], fallback: 'Nom no disponible'),
      officialName: _asString(name['official'], fallback: 'Nom oficial no disponible'),
      capital: capital,
      region: _asString(json['region'], fallback: 'Regió no disponible'),
      subregion: _asString(json['subregion'], fallback: 'Subregió no disponible'),
      population: _asInt(json['population']),
      flagPngUrl: _asString(flags['png'], fallback: ''),
      latitude: _asDouble(selectedLatLng[0]),
      longitude: _asDouble(selectedLatLng[1]),
    );
  }

  String get formattedPopulation {
    final raw = population.toString();
    return raw.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
  }

  static Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return <String, dynamic>{};
  }

  static List<dynamic> _asList(dynamic value) {
    if (value is List) {
      return value;
    }
    return <dynamic>[];
  }

  static String _asString(dynamic value, {required String fallback}) {
    if (value == null) {
      return fallback;
    }
    final text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }

  static int _asInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '') ?? 0;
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
      throw const FormatException('Coordenada no vàlida.');
    }
    return parsed;
  }
}
