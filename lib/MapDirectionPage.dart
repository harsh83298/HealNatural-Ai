// ignore: file_names
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';

const String googleApiKey = 'AIzaSyDK1O8P2XRVklfhNezKrLGtQjjtmyOpbqk';

class MapDirectionPage extends StatefulWidget {
  final LatLng origin;
  final LatLng destinationLatLng;

  const MapDirectionPage({
    super.key,
    required this.origin,
    required this.destinationLatLng, required String destinationAddress,
  });

  @override
  State<MapDirectionPage> createState() => _MapDirectionPageState();
}

class _MapDirectionPageState extends State<MapDirectionPage> {
  GoogleMapController? _mapController;
  final Set<Polyline> _polylines = {};
  final List<LatLng> _polylineCoordinates = [];
  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _addMarkers();
    _drawRoute();
  }

  void _addMarkers() {
    _markers.add(
      Marker(
        markerId: const MarkerId("origin"),
        position: widget.origin,
        infoWindow: const InfoWindow(title: "Your Location"),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      ),
    );
    _markers.add(
      Marker(
        markerId: const MarkerId("destination"),
        position: widget.destinationLatLng,
        infoWindow: const InfoWindow(title: "Medical Store"),
      ),
    );
  }

  Future<void> _drawRoute() async {
    PolylinePoints polylinePoints = PolylinePoints();
    final result = await polylinePoints.getRouteBetweenCoordinates(
      googleApiKey,
      PointLatLng(widget.origin.latitude, widget.origin.longitude),
      PointLatLng(widget.destinationLatLng.latitude, widget.destinationLatLng.longitude),
    );

    if (result.points.isNotEmpty) {
      _polylineCoordinates.clear();
      for (var point in result.points) {
        _polylineCoordinates.add(LatLng(point.latitude, point.longitude));
      }

      setState(() {
        _polylines.add(
          Polyline(
            polylineId: const PolylineId("route"),
            color: Colors.blue,
            width: 5,
            points: _polylineCoordinates,
          ),
        );
      });

      _mapController?.animateCamera(
        CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: LatLng(
              widget.origin.latitude < widget.destinationLatLng.latitude
                  ? widget.origin.latitude
                  : widget.destinationLatLng.latitude,
              widget.origin.longitude < widget.destinationLatLng.longitude
                  ? widget.origin.longitude
                  : widget.destinationLatLng.longitude,
            ),
            northeast: LatLng(
              widget.origin.latitude > widget.destinationLatLng.latitude
                  ? widget.origin.latitude
                  : widget.destinationLatLng.latitude,
              widget.origin.longitude > widget.destinationLatLng.longitude
                  ? widget.origin.longitude
                  : widget.destinationLatLng.longitude,
            ),
          ),
          50,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Direction to Medical Store")),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: widget.origin,
          zoom: 14,
        ),
        onMapCreated: (controller) => _mapController = controller,
        polylines: _polylines,
        markers: _markers,
        myLocationEnabled: true,
      ),
    );
  }
}
