import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class MapViewerScreen extends StatelessWidget {
  final double latitude;
  final double longitude;
  final String locationName;

  static const Color _warmPrimary = Color(0xFFD84315);

  const MapViewerScreen({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.locationName,
  });

  @override
  Widget build(BuildContext context) {
    final LatLng location = LatLng(latitude, longitude);

    return Scaffold(
      appBar: AppBar(
        title: Text(locationName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
        backgroundColor: _warmPrimary,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: location,
          zoom: 15,
        ),
        markers: {
          Marker(
            markerId: MarkerId(locationName),
            position: location,
            infoWindow: InfoWindow(title: locationName),
          ),
        },
        myLocationButtonEnabled: false,
        zoomControlsEnabled: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final url = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=${latitude},${longitude}');
          if (await canLaunchUrl(url)) await launchUrl(url, mode: LaunchMode.externalApplication);
        },
        label: const Text('فتح في جوجل مابس', style: TextStyle(fontFamily: 'Cairo')),
        icon: const Icon(Icons.directions),
        backgroundColor: _warmPrimary,
      ),
    );
  }
}