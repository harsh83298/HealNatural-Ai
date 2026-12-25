import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';

class MedicalStorePage extends StatefulWidget {
  const MedicalStorePage({super.key});

  @override
  State<MedicalStorePage> createState() => _MedicalStorePageState();
}

class _MedicalStorePageState extends State<MedicalStorePage> {
  final TextEditingController _searchController = TextEditingController();
  Position? _currentPosition;
  List<Map<String, dynamic>> _stores = [];
  bool _isLoading = false;
  String _errorMessage = '';
  String _searchQuery = '';
  final double _radiusInKm = 20; // Default radius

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

      await _fetchStores();
    } catch (e) {
      setState(() {
        _errorMessage = 'Error getting location: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchStores() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      String overpassQuery;

      if (_searchQuery.isNotEmpty) {
        final geocodeUrl =
            'https://nominatim.openstreetmap.org/search?'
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
            _stores = [];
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
            _errorMessage = 'No medical stores found';
            _stores = [];
          });
          return;
        }

        List<Map<String, dynamic>> stores =
            data['elements'].map<Map<String, dynamic>>((element) {
              double lat = element['lat'] ?? element['center']?['lat'];
              double lng = element['lon'] ?? element['center']?['lon'];

              return {
                'name': element['tags']?['name'] ?? 'Unnamed Facility',
                'address':
                    element['tags']?['addr:full'] ??
                    _formatAddress({
                      'road': element['tags']?['addr:street'],
                      'city': element['tags']?['addr:city'],
                      'state': element['tags']?['addr:state'],
                      'postcode': element['tags']?['addr:postcode'],
                    }),
                'lat': lat,
                'lng': lng,
                'distance':
                    _currentPosition != null && _searchQuery.isEmpty
                        ? _calculateDistance(lat, lng)
                        : null,
                'type': element['tags']?['amenity'] ?? 'pharmacy',
              };
            }).toList();

        // Sort stores by distance if current position is available and not searching
        if (_currentPosition != null && _searchQuery.isEmpty) {
          stores.sort((a, b) => a['distance'].compareTo(b['distance']));
        }

        setState(() {
          _stores = stores;
        });
      } else {
        throw Exception('Overpass API error: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: ${e.toString()}';
        _stores = [];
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
        1000; // Convert to kilometers
  }

  String _buildOverpassQuery(double lat, double lon) {
    final double minRadiusInMeters = _radiusInKm * 1000;
    return """
    [out:json][timeout:25];
    (
      node["amenity"="pharmacy"](around:$minRadiusInMeters,$lat,$lon);
      way["amenity"="pharmacy"](around:$minRadiusInMeters,$lat,$lon);
      relation["amenity"="pharmacy"](around:$minRadiusInMeters,$lat,$lon);
      node["shop"="chemist"](around:$minRadiusInMeters,$lat,$lon);
      way["shop"="chemist"](around:$minRadiusInMeters,$lat,$lon);
      relation["shop"="chemist"](around:$minRadiusInMeters,$lat,$lon);
      node["shop"="medical"](around:$minRadiusInMeters,$lat,$lon);
      way["shop"="medical"](around:$minRadiusInMeters,$lat,$lon);
      relation["shop"="medical"](around:$minRadiusInMeters,$lat,$lon);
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
        title: const Text('Nearby Medical Stores'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _searchController.clear();
              setState(() {
                _searchQuery = '';
              });
              _fetchStores();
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
                    _fetchStores();
                  },
                ),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (value) {
                setState(() {
                  _searchQuery = value.trim();
                });
                _fetchStores();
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
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (_stores.isEmpty)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.local_hospital,
                        size: 64,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _searchQuery.isNotEmpty
                            ? 'No medical stores found for "$_searchQuery"'
                            : 'No medical stores found nearby',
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
                  itemCount: _stores.length,
                  itemBuilder: (context, index) {
                    final store = _stores[index];
                    final distance =
                        store['distance'] != null
                            ? '${store['distance'].toStringAsFixed(2)} km'
                            : 'View on map';

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        leading: const Icon(
                          Icons.local_pharmacy,
                          color: Colors.blue,
                        ),
                        title: Text(store['name']),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(store['address']),
                            Text('Distance: $distance'),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.directions),
                          onPressed:
                              () => _launchMaps(store['lat'], store['lng']),
                        ),
                        onTap: () => _launchMaps(store['lat'], store['lng']),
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
