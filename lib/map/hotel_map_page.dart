import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

class HotelMapPage extends StatefulWidget {
  const HotelMapPage({
    super.key,
    this.watchHotels,
    this.loadHotels,
    this.locationServiceEnabled,
    this.checkLocationPermission,
    this.requestLocationPermission,
    this.getCurrentPosition,
    this.openAppSettings,
    this.calculateDistance,
    this.mapController,
  });

  final Stream<List<Map<String, dynamic>>> Function()? watchHotels;
  final Future<List<Map<String, dynamic>>> Function()? loadHotels;
  final Future<bool> Function()? locationServiceEnabled;
  final Future<LocationPermission> Function()? checkLocationPermission;
  final Future<LocationPermission> Function()? requestLocationPermission;
  final Future<Position> Function()? getCurrentPosition;
  final Future<bool> Function()? openAppSettings;
  final double Function(double, double, double, double)? calculateDistance;
  final MapController? mapController;

  @override
  State<HotelMapPage> createState() => _HotelMapPageState();
}

class _HotelMapPageState extends State<HotelMapPage> {
  // FCSIT, Universiti Malaysia Sarawak
  static const LatLng _fcsitLocation = LatLng(1.4604, 110.4280);

  late final MapController _mapController = widget.mapController ?? MapController();

  LatLng? _currentLocation;

  bool _isLocating = false;
  bool _isFindingHotel = false;

  static const double _initialZoom = 16.0;

  Stream<List<Map<String, dynamic>>> _watchHotels() {
    if (widget.watchHotels != null) return widget.watchHotels!();
    return FirebaseFirestore.instance.collection('hotels').snapshots().map(
      (snapshot) => snapshot.docs.map((hotel) => hotel.data()).toList(),
    );
  }

  Future<List<Map<String, dynamic>>> _loadHotels() async {
    if (widget.loadHotels != null) return widget.loadHotels!();
    final snapshot = await FirebaseFirestore.instance
        .collection('hotels')
        .get();
    return snapshot.docs.map((hotel) => hotel.data()).toList();
  }

  Future<bool> _isLocationServiceEnabled() =>
      widget.locationServiceEnabled?.call() ??
      Geolocator.isLocationServiceEnabled();

  Future<LocationPermission> _checkLocationPermission() =>
      widget.checkLocationPermission?.call() ?? Geolocator.checkPermission();

  Future<LocationPermission> _requestLocationPermission() =>
      widget.requestLocationPermission?.call() ?? Geolocator.requestPermission();

  Future<Position> _getCurrentPosition() =>
      widget.getCurrentPosition?.call() ??
      Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );

  Future<bool> _openAppSettings() =>
      widget.openAppSettings?.call() ?? Geolocator.openAppSettings();

  double _distanceBetween(double startLatitude, double startLongitude,
      double endLatitude, double endLongitude) =>
      widget.calculateDistance?.call(
        startLatitude, startLongitude, endLatitude, endLongitude,
      ) ?? Geolocator.distanceBetween(
        startLatitude, startLongitude, endLatitude, endLongitude,
      );

  // --------------------------------------------------
  // MAP CONTROLS
  // --------------------------------------------------

  void _zoomIn() {
    final camera = _mapController.camera;
    _mapController.move(camera.center, camera.zoom + 1);
  }

  void _zoomOut() {
    final camera = _mapController.camera;
    _mapController.move(camera.center, camera.zoom - 1);
  }

  void _rotateLeft() {
    _mapController.rotate(
      _mapController.camera.rotation - 15,
    );
  }

  void _rotateRight() {
    _mapController.rotate(
      _mapController.camera.rotation + 15,
    );
  }

  // Locate FCSIT
  void _locateFCSIT() {
    _mapController.move(_fcsitLocation, _initialZoom);
    _mapController.rotate(0);

    _showLocationMessage(
      'FCSIT, Universiti Malaysia Sarawak',
    );
  }

  // --------------------------------------------------
  // FIRESTORE HOTEL MARKERS
  // --------------------------------------------------

  Widget _buildHotelMarkers() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _watchHotels(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const MarkerLayer(markers: []);
        }

        if (!snapshot.hasData) {
          return const MarkerLayer(markers: []);
        }

        final hotels = snapshot.data!;

        final markers = hotels.map((data) {

          final latitude =
              (data['latitude'] as num?)?.toDouble();

          final longitude =
              (data['longitude'] as num?)?.toDouble();

          final name =
              data['name'] as String? ?? 'Unnamed Hotel';

          final location =
              data['location'] as String? ?? 'Location unavailable';

          // Skip hotels without coordinates.
          if (latitude == null || longitude == null) {
            return null;
          }

          return Marker(
            point: LatLng(latitude, longitude),
            width: 120,
            height: 75,
            alignment: Alignment.topCenter,
            child: GestureDetector(
              onTap: () {
                _showHotelDetails(
                  name: name,
                  location: location,
                  latitude: latitude,
                  longitude: longitude,
                );
              },
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.location_on,
                    color: Colors.red,
                    size: 38,
                  ),
                  Icon(
                    Icons.circle,
                    color: Colors.red,
                    size: 8,
                  ),
                ],
              ),
            ),
          );
        }).whereType<Marker>().toList();

        return MarkerLayer(markers: markers);
      },
    );
  }

  // Display hotel information when a marker is tapped.
  void _showHotelDetails({
    required String name,
    required String location,
    required double latitude,
    required double longitude,
  }) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Text('Location: $location'),
                const SizedBox(height: 8),
                Text('Latitude: $latitude'),
                const SizedBox(height: 8),
                Text('Longitude: $longitude'),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);

                      _mapController.move(
                        LatLng(latitude, longitude),
                        _initialZoom,
                      );
                    },
                    icon: const Icon(Icons.location_searching),
                    label: const Text('Show on Map'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --------------------------------------------------
  // CURRENT USER LOCATION MARKER
  // --------------------------------------------------

  Widget _buildCurrentLocationMarker() {
    if (_currentLocation == null) {
      return const MarkerLayer(markers: []);
    }

    return MarkerLayer(
      markers: [
        Marker(
          point: _currentLocation!,
          width: 50,
          height: 50,
          child: const Icon(
            Icons.my_location,
            color: Colors.blue,
            size: 38,
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // LOCATION MESSAGES
  // --------------------------------------------------

  void _showLocationMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // --------------------------------------------------
  // LOCATE ME
  // --------------------------------------------------

  Future<void> _locateMe() async {
    if (_isLocating) return;

    setState(() {
      _isLocating = true;
    });

    try {
      // Check whether GPS is enabled.
      final serviceEnabled = await _isLocationServiceEnabled();

      if (!serviceEnabled) {
        _showLocationMessage(
          'Location services are disabled. Please enable GPS.',
        );
        return;
      }

      // Check location permission.
      LocationPermission permission =
          await _checkLocationPermission();

      if (permission == LocationPermission.denied) {
        permission = await _requestLocationPermission();
      }

      // Permission denied.
      if (permission == LocationPermission.denied) {
        _showLocationMessage(
          'Location permission denied. Please allow location access.',
        );
        return;
      }

      // Permission permanently denied.
      if (permission == LocationPermission.deniedForever) {
        _showLocationMessage(
          'Location permission permanently denied. Please enable it in App Settings.',
        );

        await _openAppSettings();
        return;
      }

      // Retrieve current GPS coordinates.
      final position = await _getCurrentPosition();

      final userLocation = LatLng(
        position.latitude,
        position.longitude,
      );

      if (!mounted) return;

      setState(() {
        _currentLocation = userLocation;
      });

      // Move map to current position.
      _mapController.move(userLocation, _initialZoom);

      _showLocationMessage(
        'Your current location has been found.',
      );
    } catch (e) {
      _showLocationMessage(
        'Unable to retrieve your location. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLocating = false;
        });
      }
    }
  }

  // --------------------------------------------------
  // FIND NEAREST HOTEL
  // --------------------------------------------------

  Future<void> _findNearestHotel() async {
    if (_isFindingHotel) return;

    // Get the user's location first if necessary.
    if (_currentLocation == null) {
      await _locateMe();

      if (!mounted || _currentLocation == null) {
        return;
      }
    }

    setState(() {
      _isFindingHotel = true;
    });

    try {
      final userLocation = _currentLocation!;

      // Retrieve hotels from Firestore.
      final hotels = await _loadHotels();

      String? nearestHotel;
      LatLng? nearestHotelLocation;

      double shortestDistance = double.infinity;

      for (final data in hotels) {

        final latitude =
            (data['latitude'] as num?)?.toDouble();

        final longitude =
            (data['longitude'] as num?)?.toDouble();

        if (latitude == null || longitude == null) {
          continue;
        }

        // Calculate distance between user and hotel.
        final distance = _distanceBetween(
          userLocation.latitude,
          userLocation.longitude,
          latitude,
          longitude,
        );

        if (distance < shortestDistance) {
          shortestDistance = distance;

          nearestHotel =
              data['name'] as String? ?? 'Unnamed Hotel';

          nearestHotelLocation = LatLng(
            latitude,
            longitude,
          );
        }
      }

      if (!mounted) return;

      if (nearestHotel == null ||
          nearestHotelLocation == null) {
        _showLocationMessage(
          'No hotels with valid coordinates were found.',
        );
        return;
      }

      // Move map to the nearest hotel's location.
      _mapController.move(
        nearestHotelLocation,
        _initialZoom,
      );

      final distanceText = shortestDistance >= 1000
          ? '${(shortestDistance / 1000).toStringAsFixed(2)} km'
          : '${shortestDistance.toStringAsFixed(0)} m';

      _showLocationMessage(
        'Nearest hotel: $nearestHotel ($distanceText away)',
      );
    } catch (e) {
      _showLocationMessage(
        'Unable to find the nearest hotel. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isFindingHotel = false;
        });
      }
    }
  }

  // --------------------------------------------------
  // FCSIT INFORMATION CARD
  // --------------------------------------------------

  Widget _buildFCSITCard() {
    return Positioned(
      left: 16,
      right: 16,
      bottom: 20,
      child: Card(
        elevation: 4,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _locateFCSIT,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(
                  Icons.school,
                  color: Colors.blue,
                  size: 30,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'FCSIT',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Universiti Malaysia Sarawak',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.my_location,
                  color: Colors.blue,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // MAP BUTTON
  // --------------------------------------------------

  Widget _buildMapButton({
    required String tooltip,
    required IconData icon,
    required VoidCallback? onPressed,
    bool isLoading = false,
  }) {
    return Material(
      elevation: 4,
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              )
            : Icon(
                icon,
                color: Colors.black87,
              ),
      ),
    );
  }

  // --------------------------------------------------
  // BUILD UI
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hotel Location Map'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Map
          FlutterMap(
            mapController: _mapController,
            options: const MapOptions(
              initialCenter: _fcsitLocation,
              initialZoom: _initialZoom,
              minZoom: 5,
              maxZoom: 19,
            ),
            children: [
              // OpenStreetMap tiles
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName:
                    'com.example.hotel_reservation_app',
              ),

              // Hotel markers from Firestore
              _buildHotelMarkers(),

              // Current user location
              _buildCurrentLocationMarker(),

              // Map attribution
              ExpandableAttributionLayer(
                expandedBuilder: (context) {
                  return const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text(
                      '© OpenStreetMap contributors',
                      style: TextStyle(fontSize: 12),
                    ),
                  );
                },
              ),
            ],
          ),

          // Map controls
          Positioned(
            top: 12,
            right: 12,
            child: Column(
              children: [
                _buildMapButton(
                  tooltip: 'Zoom in',
                  icon: Icons.add,
                  onPressed: _zoomIn,
                ),
                const SizedBox(height: 8),

                _buildMapButton(
                  tooltip: 'Zoom out',
                  icon: Icons.remove,
                  onPressed: _zoomOut,
                ),
                const SizedBox(height: 8),

                _buildMapButton(
                  tooltip: 'Rotate left',
                  icon: Icons.rotate_left,
                  onPressed: _rotateLeft,
                ),
                const SizedBox(height: 8),

                _buildMapButton(
                  tooltip: 'Rotate right',
                  icon: Icons.rotate_right,
                  onPressed: _rotateRight,
                ),
                const SizedBox(height: 8),

                // Locate FCSIT
                _buildMapButton(
                  tooltip: 'Locate FCSIT',
                  icon: Icons.school,
                  onPressed: _locateFCSIT,
                ),
                const SizedBox(height: 8),

                // Locate Me
                _buildMapButton(
                  tooltip: 'Locate Me',
                  icon: Icons.person_pin_circle,
                  onPressed: _isLocating ? null : _locateMe,
                  isLoading: _isLocating,
                ),
                const SizedBox(height: 8),

                // Find Nearest Hotel
                _buildMapButton(
                  tooltip: 'Find Nearest Hotel',
                  icon: Icons.hotel,
                  onPressed: _isFindingHotel
                      ? null
                      : _findNearestHotel,
                  isLoading: _isFindingHotel,
                ),
              ],
            ),
          ),

          // FCSIT information card
          _buildFCSITCard(),
        ],
      ),
    );
  }
}
