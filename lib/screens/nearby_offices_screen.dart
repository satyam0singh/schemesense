import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/app_constants.dart';
import '../models/office_model.dart';
import '../services/api_service.dart';

class NearbyOfficesScreen extends StatefulWidget {
  const NearbyOfficesScreen({Key? key}) : super(key: key);

  @override
  State<NearbyOfficesScreen> createState() => _NearbyOfficesScreenState();
}

class _NearbyOfficesScreenState extends State<NearbyOfficesScreen> {
  Position? _currentPosition;
  List<OfficeModel> _offices = [];
  bool _isLoading = true;
  String _loadingMessage = 'Accessing location...';
  
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _initLocationAndOffices();
  }

  Future<void> _initLocationAndOffices() async {
    try {
      // 1. Check permissions
      setState(() => _loadingMessage = 'Checking permissions...');
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw 'Location services are disabled.';
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw 'Location permissions are denied';
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        throw 'Location permissions are permanently denied, we cannot request permissions.';
      }

      // 2. Get current position
      setState(() => _loadingMessage = 'Fetching your location...');
      Position position = await Geolocator.getCurrentPosition();
      
      // 3. Fetch offices from backend
      setState(() => _loadingMessage = 'Finding nearest help centers...');
      List<OfficeModel> offices = await ApiService.getNearestOffices(
        lat: position.latitude,
        lng: position.longitude,
      );

      if (mounted) {
        setState(() {
          _currentPosition = position;
          _offices = offices;
          _isLoading = false;
          _createMarkers();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  void _createMarkers() {
    final markers = <Marker>{};

    // User marker
    if (_currentPosition != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('user_location'),
          position: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          infoWindow: const InfoWindow(title: 'Your Location'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        ),
      );
    }

    // Office markers
    for (var i = 0; i < _offices.length; i++) {
      final office = _offices[i];
      markers.add(
        Marker(
          markerId: MarkerId('office_$i'),
          position: LatLng(office.lat, office.lng),
          infoWindow: InfoWindow(
            title: office.name,
            snippet: '${office.type} • ${office.address}',
          ),
          onTap: () {
            // Optional: scroll the list below to this office
          },
        ),
      );
    }

    setState(() => _markers = markers);
  }

  Future<void> _openInGoogleMaps(double lat, double lng) async {
    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Help Centers'),
        backgroundColor: AppColors.navy,
      ),
      body: _isLoading
          ? _buildLoadingState()
          : Stack(
              children: [
                _buildMap(),
                _buildOfficeList(),
              ],
            ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 16),
          Text(_loadingMessage, style: const TextStyle(color: AppColors.textMedium)),
        ],
      ),
    );
  }

  Widget _buildMap() {
    if (_currentPosition == null) return const Center(child: Text('Location unavailable'));

    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
        zoom: 14, // Updated to 14 as per checklist
      ),
      onMapCreated: (controller) {},
      markers: _markers,
      myLocationEnabled: true,
      myLocationButtonEnabled: true,
      zoomControlsEnabled: false,
      padding: const EdgeInsets.only(bottom: 180),
    );
  }

  Widget _buildOfficeList() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: 180,
        margin: const EdgeInsets.only(bottom: 24),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: _offices.length,
          itemBuilder: (context, index) {
            final office = _offices[index];
            return _buildOfficeCard(office);
          },
        ),
      ),
    );
  }

  Widget _buildOfficeCard(OfficeModel office) {
    return Container(
      width: 300,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  office.name,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.navy),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  office.type,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            office.address,
            style: const TextStyle(fontSize: 12, color: AppColors.textLight),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${office.distance.toStringAsFixed(1)} km away',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
              ),
              ElevatedButton.icon(
                onPressed: () => _openInGoogleMaps(office.lat, office.lng),
                icon: const Icon(Icons.directions, size: 16),
                label: const Text('Directions', style: TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
