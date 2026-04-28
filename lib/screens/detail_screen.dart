import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../models/country.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({
    required this.country,
    super.key,
  });

  final Country country;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late final WeatherService _weatherService;
  late Future<Weather> _weatherFuture;

  @override
  void initState() {
    super.initState();
    _weatherService = WeatherService();
    _weatherFuture = _loadWeather();
  }

  @override
  void dispose() {
    _weatherService.close();
    super.dispose();
  }

  Future<Weather> _loadWeather() {
    return _weatherService.getCurrentWeather(
      latitude: widget.country.latitude,
      longitude: widget.country.longitude,
    );
  }

  void _retryWeather() {
    setState(() {
      _weatherFuture = _loadWeather();
    });
  }

  @override
  Widget build(BuildContext context) {
    final country = widget.country;

    return Scaffold(
      appBar: AppBar(
        title: Text(country.commonName),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            _CountryCard(country: country),
            const SizedBox(height: 16),
            FutureBuilder<Weather>(
              future: _weatherFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const _LoadingWeatherCard();
                }

                if (snapshot.hasError) {
                  return _WeatherErrorCard(
                    message: _weatherErrorMessage(snapshot.error),
                    onRetry: _retryWeather,
                  );
                }

                final weather = snapshot.data;
                if (weather == null) {
                  return _WeatherErrorCard(
                    message: 'No hi ha dades meteorològiques disponibles.',
                    onRetry: _retryWeather,
                  );
                }

                return _WeatherCard(
                  country: country,
                  weather: weather,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _weatherErrorMessage(Object? error) {
    if (error is SocketException) {
      return 'No hi ha connexió a Internet.';
    }
    if (error is TimeoutException) {
      return 'La petició meteorològica ha trigat massa.';
    }
    if (error is FormatException) {
      return 'Open-Meteo ha retornat una resposta amb format inesperat.';
    }
    return 'No s’ha pogut carregar la meteorologia.';
  }
}

class _CountryCard extends StatelessWidget {
  const _CountryCard({required this.country});

  final Country country;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (country.flagPngUrl.isNotEmpty)
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                country.flagPngUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Center(
                  child: Icon(Icons.flag_outlined, size: 64),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: <Widget>[
                _InfoTile(
                  icon: Icons.badge_outlined,
                  title: 'Nom comú',
                  value: country.commonName,
                ),
                _InfoTile(
                  icon: Icons.account_balance_outlined,
                  title: 'Nom oficial',
                  value: country.officialName,
                ),
                _InfoTile(
                  icon: Icons.location_city_outlined,
                  title: 'Capital',
                  value: country.capital,
                ),
                _InfoTile(
                  icon: Icons.map_outlined,
                  title: 'Regió',
                  value: '${country.region} · ${country.subregion}',
                ),
                _InfoTile(
                  icon: Icons.groups_outlined,
                  title: 'Població',
                  value: country.formattedPopulation,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingWeatherCard extends StatelessWidget {
  const _LoadingWeatherCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Column(
            children: <Widget>[
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text('Carregant meteorologia...'),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeatherCard extends StatelessWidget {
  const _WeatherCard({
    required this.country,
    required this.weather,
  });

  final Country country;
  final Weather weather;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: <Widget>[
            Text(
              'Meteorologia actual a ${country.capital}',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            _InfoTile(
              icon: Icons.thermostat_outlined,
              title: 'Temperatura',
              value: '${weather.temperature.toStringAsFixed(1)} °C',
            ),
            _InfoTile(
              icon: Icons.air_outlined,
              title: 'Vent',
              value: '${weather.windSpeed.toStringAsFixed(1)} km/h',
            ),
            _InfoTile(
              icon: Icons.wb_sunny_outlined,
              title: 'Condició',
              value: weather.conditionDescription,
            ),
            _InfoTile(
              icon: Icons.access_time_outlined,
              title: 'Actualitzat',
              value: weather.time,
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherErrorCard extends StatelessWidget {
  const _WeatherErrorCard({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: <Widget>[
            Icon(
              Icons.cloud_off_outlined,
              color: Theme.of(context).colorScheme.onErrorContainer,
              size: 40,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onErrorContainer,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(value),
      contentPadding: EdgeInsets.zero,
    );
  }
}
