import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/country.dart';

class CountriesService {
  CountriesService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<Country> searchCountryByName(String countryName) async {
    final query = countryName.trim();

    if (query.isEmpty) {
      throw const CountryException('Escriu el nom d’un país.');
    }

    final uri = Uri.https(
      'restcountries.com',
      '/v3.1/name/$query',
      <String, String>{
        'fullText': 'false',
      },
    );

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 404) {
      throw CountryNotFoundException(query);
    }

    if (response.statusCode != 200) {
      throw CountryException(
        'REST Countries ha retornat l’error ${response.statusCode}.',
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));

    if (decoded is! List || decoded.isEmpty) {
      throw const CountryException('La resposta de REST Countries no és vàlida.');
    }

    final firstCountry = decoded.first;

    if (firstCountry is! Map<String, dynamic>) {
      throw const CountryException('El país rebut no té el format esperat.');
    }

    return Country.fromJson(firstCountry);
  }

  void close() {
    _client.close();
  }
}

class CountryException implements Exception {
  const CountryException(this.message);

  final String message;

  @override
  String toString() => message;
}

class CountryNotFoundException extends CountryException {
  CountryNotFoundException(String query)
      : super('No s’ha trobat el país "$query". Prova d’escriure’l en anglès.');
}
