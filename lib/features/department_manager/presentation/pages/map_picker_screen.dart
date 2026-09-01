import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  LatLng _pickedLocation = const LatLng(24.4539, 54.3773);
  GoogleMapController? _controller;

  // Warm theme color constant
  static const Color _warmPrimary = Color(0xFFD84315);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('حدد الموقع من الخريطة', style: TextStyle(fontFamily: 'Cairo')),
        backgroundColor: _warmPrimary,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(target: _pickedLocation, zoom: 12),
            onMapCreated: (c) => _controller = c,
            onCameraMove: (pos) => setState(() => _pickedLocation = pos.target),
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: false,
            liteModeEnabled: false,
          ),

          // مركز الخريطة مؤشر ثابت (pin)
          const Center(
            child: IgnorePointer(
              child: Icon(Icons.location_pin, size: 56, color: Color(0xFFD84315)),
            ),
          ),

          // بطاقة معلومات صغيرة تعرض الإحداثيات
          Positioned(
            left: 16, right: 16, bottom: 100,
            child: Card(
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    const Icon(Icons.my_location, color: Colors.blueGrey),
                    const SizedBox(width: 12),
                    Expanded(child: Text('Lat: ${_pickedLocation.latitude.toStringAsFixed(5)} • Lng: ${_pickedLocation.longitude.toStringAsFixed(5)}', style: const TextStyle(fontFamily: 'Cairo'))),
                    TextButton(onPressed: () async { if (_controller != null) { final pos = await _controller!.getLatLng(ScreenCoordinate(x: MediaQuery.of(context).size.width ~/2, y: MediaQuery.of(context).size.height ~/2)); setState(() => _pickedLocation = pos); } }, child: const Text('تحديث'))
                  ],
                ),
              ),
            ),
          ),

          // زر التأكيد
          Positioned(
            left: 24, right: 24, bottom: 24,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pop(_pickedLocation),
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('تأكيد الموقع', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(backgroundColor: _warmPrimary, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 6, shadowColor: _warmPrimary.withOpacity(0.3)),
            ),
          ),
        ],
      ),
    );
  }
}