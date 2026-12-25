import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';

class ClinicPage extends StatefulWidget {
  const ClinicPage({super.key});

  @override
  State<ClinicPage> createState() => _ClinicPageState();
}

class _ClinicPageState extends State<ClinicPage> {
  final TextEditingController _searchController = TextEditingController();
  Position? _currentPosition;
  List<Map<String, dynamic>> _clinics = [];
  bool _isLoading = false;
  String _errorMessage = '';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _errorMessage = 'Location services are disabled.';
          _isLoading = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _errorMessage = 'Location permissions are denied';
            _isLoading = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _errorMessage = 'Location permissions are permanently denied';
          _isLoading = false;
        });
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );

      setState(() {
        _currentPosition = position;
      });

      await _fetchClinics();
    } catch (e) {
      setState(() {
        _errorMessage = 'Error getting location: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchClinics() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      String overpassQuery;

      if (_searchQuery.isNotEmpty) {
        final geocodeUrl = 'https://nominatim.openstreetmap.org/search?'
            'format=json&q=${Uri.encodeComponent(_searchQuery)}&limit=1';

        final geocodeResponse = await http.get(
          Uri.parse(geocodeUrl),
          headers: {'User-Agent': 'HealthcareApp'},
        );

        if (geocodeResponse.statusCode != 200) {
          throw Exception('Failed to geocode location');
        }

        final geoData = json.decode(geocodeResponse.body);
        if (geoData.isEmpty) {
          setState(() {
            _errorMessage = 'Invalid location entered';
            _clinics = [];
          });
          return;
        }

        double lat = double.parse(geoData[0]['lat']);
        double lon = double.parse(geoData[0]['lon']);

        overpassQuery = _buildOverpassQuery(lat, lon);
      } else if (_currentPosition != null) {
        overpassQuery = _buildOverpassQuery(
          _currentPosition!.latitude,
          _currentPosition!.longitude,
        );
      } else {
        setState(() {
          _errorMessage = 'Location not available';
          _isLoading = false;
        });
        return;
      }

      final response = await http.post(
        Uri.parse('https://overpass-api.de/api/interpreter'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: 'data=$overpassQuery',
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['elements'].isEmpty) {
          setState(() {
            _errorMessage = 'No medical facilities found';
            _clinics = [];
          });
          return;
        }

        setState(() {
          _clinics = data['elements'].map<Map<String, dynamic>>((element) {
            return {
              'name': element['tags']?['name'] ?? 'Unnamed Facility',
              'address': element['tags']?['addr:full'] ??
                  _formatAddress({
                    'road': element['tags']?['addr:street'],
                    'city': element['tags']?['addr:city'],
                    'state': element['tags']?['addr:state'],
                    'postcode': element['tags']?['addr:postcode'],
                  }),
              'lat': element['lat'],
              'lng': element['lon'],
              'type': element['tags']?['amenity'] ?? 'medical',
            };
          }).toList();
        });
      } else {
        throw Exception('Overpass API error: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: ${e.toString()}';
        _clinics = [];
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _formatAddress(Map<String, dynamic> address) {
    return [
      address['road'],
      address['neighbourhood'],
      address['suburb'],
      address['city_district'],
      address['city'],
      address['state'],
      address['postcode'],
    ].where((part) => part != null).join(', ');
  }

  double _calculateDistance(double lat, double lng) {
    if (_currentPosition == null) return 0;
    return Geolocator.distanceBetween(
          _currentPosition!.latitude,
          _currentPosition!.longitude,
          lat,
          lng,
        ) /
        1000;
  }

  String _buildOverpassQuery(double lat, double lon) {
    const double radiusInMeters = 12000; // 12km
    return """
    [out:json][timeout:20];
    (
      node["amenity"~"clinic|hospital|doctors"](around:$radiusInMeters,$lat,$lon);
      way["amenity"~"clinic|hospital|doctors"](around:$radiusInMeters,$lat,$lon);
      relation["amenity"~"clinic|hospital|doctors"](around:$radiusInMeters,$lat,$lon);
    );
    out center;
    """;
  }

  void _launchMaps(double lat, double lng) async {
    final url = Uri.parse(
      'https://www.openstreetmap.org/directions?engine=osrm_car&route=${_currentPosition?.latitude ?? lat},${_currentPosition?.longitude ?? lng};$lat,$lng',
    );

    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      setState(() {
        _errorMessage = 'Could not launch maps';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Clinics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _searchController.clear();
              setState(() {
                _searchQuery = '';
              });
              _fetchClinics();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by area or city (e.g. Kothrud, Pune)',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    setState(() {
                      _searchQuery = _searchController.text.trim();
                    });
                    _fetchClinics();
                  },
                ),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (value) {
                setState(() {
                  _searchQuery = value.trim();
                });
                _fetchClinics();
              },
            ),
            const SizedBox(height: 16),
            if (_currentPosition != null && _searchQuery.isEmpty)
              Text(
                'Your Location: (${_currentPosition!.latitude.toStringAsFixed(4)}, '
                '${_currentPosition!.longitude.toStringAsFixed(4)})',
                style: TextStyle(color: Colors.grey[600]),
              ),
            if (_errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  _errorMessage,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            if (_isLoading)
              const Expanded(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_clinics.isEmpty)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.local_hospital, size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      Text(
                        _searchQuery.isNotEmpty
                            ? 'No clinics found for "$_searchQuery"'
                            : 'No clinics found nearby',
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _getCurrentLocation,
                        child: const Text('Try again with current location'),
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: _clinics.length,
                  itemBuilder: (context, index) {
                    final clinic = _clinics[index];
                    final distance = _currentPosition != null && _searchQuery.isEmpty
                        ? '${_calculateDistance(clinic['lat'], clinic['lng']).toStringAsFixed(2)} km'
                        : 'View on map';

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        leading: const Icon(Icons.local_hospital, color: Colors.blue),
                        title: Text(clinic['name']),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(clinic['address']),
                            Text('Distance: $distance'),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.directions),
                          onPressed: () => _launchMaps(clinic['lat'], clinic['lng']),
                        ),
                        onTap: () => _launchMaps(clinic['lat'], clinic['lng']),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
