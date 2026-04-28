import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../models/country.dart';
import '../services/countries_service.dart';
import 'detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final CountriesService _countriesService = CountriesService();

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _controller.dispose();
    _countriesService.close();
    super.dispose();
  }

  Future<void> _searchCountry() async {
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final Country country = await _countriesService.searchCountryByName(
        _controller.text,
      );

      if (!mounted) {
        return;
      }

      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => DetailScreen(country: country),
        ),
      );
    } on CountryException catch (error) {
      _showError(error.message);
    } on SocketException {
      _showError('No hi ha connexió a Internet.');
    } on TimeoutException {
      _showError('La petició ha trigat massa. Prova-ho de nou.');
    } on FormatException {
      _showError('La resposta del servidor no té el format esperat.');
    } catch (_) {
      _showError('S’ha produït un error inesperat.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showError(String message) {
    if (!mounted) {
      return;
    }

    setState(() {
      _errorMessage = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final canSearch = !_isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('WorldExplorer'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Icon(
                    Icons.public,
                    size: 72,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Cerca un país',
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Escriu el nom en anglès. Exemples: Spain, France, Japan.',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _controller,
                    enabled: canSearch,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) {
                      if (canSearch) {
                        _searchCountry();
                      }
                    },
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Nom del país',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: canSearch ? _searchCountry : null,
                    icon: const Icon(Icons.travel_explore),
                    label: const Text('Cercar'),
                  ),
                  const SizedBox(height: 24),
                  if (_isLoading) const CircularProgressIndicator(),
                  if (_errorMessage != null)
                    Card(
                      color: Theme.of(context).colorScheme.errorContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.error_outline,
                              color: Theme.of(context).colorScheme.onErrorContainer,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.onErrorContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
