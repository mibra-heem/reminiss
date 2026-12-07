import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:reminiss/config.dart';
import 'package:reminiss/core/app/resources/media_res.dart';
import 'package:reminiss/core/app/widgets/my_field.dart';
import 'package:reminiss/core/extensions/context_extension.dart';
import 'package:reminiss/core/services/location_service.dart';
import 'package:reminiss/src/map/data/models/location_model.dart';

class MemoryMapScreen extends StatefulWidget {

  const MemoryMapScreen({
    super.key,
    this.initialLocation,
  });
  final LocationModel? initialLocation;

  @override
  State<MemoryMapScreen> createState() => _MemoryMapScreenState();
}

class _MemoryMapScreenState extends State<MemoryMapScreen>
    with SingleTickerProviderStateMixin {
  MapboxMap? mapboxMap;
  LocationModel? selectedLocation;
  double lng = -74.0059;
  double lat = 40.7128;
  bool isLoadingLocation = true;
  bool isSearching = false;
  String? locationError;

  final TextEditingController _searchController = TextEditingController();
  List<LocationModel> searchResults = [];
  PointAnnotationManager? annotationManager;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeLocation();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, -0.1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    _animationController.forward();
  }

  void _initializeLocation() {
    if (widget.initialLocation != null) {
      setState(() {
        selectedLocation = widget.initialLocation;
        lng = widget.initialLocation!.longitude;
        lat = widget.initialLocation!.latitude;
        isLoadingLocation = false;
      });
    } else {
      _fetchCurrentLocation();
    }
  }

  Future<void> _fetchCurrentLocation() async {
    try {
      setState(() {
        isLoadingLocation = true;
        locationError = null;
      });

      final position = await LocationService.getCurrentPosition();

      setState(() {
        lng = position.longitude;
        lat = position.latitude;
        isLoadingLocation = false;
      });
    } catch (e) {
      setState(() {
        isLoadingLocation = false;
        locationError = 'Failed to get location: $e';
        lng = -74.0059;
        lat = 40.7128;
      });
    }
  }

  Future<void> _searchLocation(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        searchResults = [];
      });
      return;
    }

    setState(() {
      isSearching = true;
    });

    try {
      final encodedQuery = Uri.encodeComponent(query);
      final url =
          'https://api.mapbox.com/geocoding/v5/mapbox.places/$encodedQuery.json'
          '?access_token=$mapboxApiKey'
          '&types=place,locality,neighborhood,address'
          '&limit=5';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final features = data['features'] as List;

        final results = features.map<LocationModel>((feature) {
          final geometry = feature['geometry']['coordinates'] as List;
          // final properties = feature['properties'] ?? {};

          debugPrint('Feature => $feature');

          return LocationModel(
            longitude: geometry[0].toDouble() as double,
            latitude: geometry[1].toDouble() as double,
            place: feature['place_name'] as String?,
          );
        }).toList();

        setState(() {
          searchResults = results;
        });
      }
    } catch (e) {
      debugPrint('Search error: $e');
    } finally {
      setState(() {
        isSearching = false;
      });
    }
  }

  void _selectSearchResult(LocationModel location) {
    setState(() {
      selectedLocation = location;
      searchResults = [];
      _searchController.clear();
    });

    _animateToLocation(location.longitude, location.latitude);
    _addMarkerAtLocation(location);

    FocusScope.of(context).unfocus();
  }

  Future<void> _animateToLocation(double longitude, double latitude) async {
    await mapboxMap?.flyTo(
      CameraOptions(
        center: Point(coordinates: Position(longitude, latitude)),
        zoom: 15,
      ),
      MapAnimationOptions(duration: 1000),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.isDark
          ? const Color(0xFF0F0F23)
          : const Color(0xFFFAFBFF),
      // Add this to prevent keyboard from pushing content up
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Stack(
            children: [
              // Main Content
              Column(
                children: [
                  // Header Section - Fixed
                  SlideTransition(
                    position: _slideAnimation,
                    child: Container(
                      color: context.isDark
                          ? const Color(0xFF0F0F23)
                          : const Color(0xFFFAFBFF),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          // App Bar
                          Row(
                            children: [
                              _buildIconButton(
                                icon: Icons.arrow_back_ios_rounded,
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  'Choose Location',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: context.color.onSurface,
                                  ),
                                ),
                              ),
                              _buildIconButton(
                                icon: Icons.my_location_rounded,
                                onPressed: _fetchCurrentLocation,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Search Bar
                          MyField(
                            hintText: 'Search for places...',
                            required: false,
                            controller: _searchController,
                            onChanged: _searchLocation,
                            prefixIcon: isSearching
                                ? Container(
                                    width: 20,
                                    height: 20,
                                    padding: const EdgeInsets.all(12),
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFFFF6B9D),
                                    ),
                                  )
                                : const Icon(Icons.search),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: Icon(
                                      Icons.clear_rounded,
                                      color: context.color.onSurface.withOpacity(
                                        0.5,
                                      ),
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {
                                        searchResults = [];
                                      });
                                    },
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Selected Location Info - Fixed
                  if (selectedLocation != null)
                    Container(
                      margin: const EdgeInsets.only(left: 20, right: 20, bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF6B9D), Color(0xFFFF8E8E)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF6B9D).withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  selectedLocation!.place ?? 'Selected Location',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '${selectedLocation!.latitude.toStringAsFixed(4)}, ${selectedLocation!.longitude.toStringAsFixed(4)}',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              context.pop(selectedLocation);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Map Section - Flexible
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: context.isDark
                              ? Colors.white.withOpacity(0.1)
                              : const Color(0xFFE8ECFF),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: context.isDark
                                ? Colors.black.withOpacity(0.3)
                                : const Color(0xFF6B73FF).withOpacity(0.08),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: isLoadingLocation
                            ? _buildLoadingWidget()
                            : _buildMapWidget(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),

              // Search Results Overlay - Positioned absolutely
              if (searchResults.isNotEmpty)
                Positioned(
                  top: 140, // Adjust this based on your header height
                  left: 20,
                  right: 20,
                  child: Material(
                    elevation: 8,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.4, // Limit height
                      ),
                      decoration: BoxDecoration(
                        color: context.isDark
                            ? const Color(0xFF1A1A3E).withOpacity(0.95)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: context.isDark
                              ? Colors.white.withOpacity(0.1)
                              : const Color(0xFFE8ECFF),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: context.isDark
                                ? Colors.black.withOpacity(0.5)
                                : const Color(0xFF6B73FF).withOpacity(0.15),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shrinkWrap: true,
                        itemCount: searchResults.length,
                        separatorBuilder: (context, index) => Divider(
                          height: 1,
                          color: context.isDark
                              ? Colors.white.withOpacity(0.1)
                              : const Color(0xFFE8ECFF),
                        ),
                        itemBuilder: (context, index) {
                          final result = searchResults[index];
                          return ListTile(
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            leading: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFFF6B9D), Color(0xFFFF8E8E)],
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.location_on_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            title: Text(
                              result.place ?? 'Unknown',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: context.color.onSurface,
                              ),
                            ),
                            subtitle: Text(
                              result.place ?? '',
                              style: TextStyle(
                                fontSize: 12,
                                color: context.color.onSurface.withOpacity(0.6),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () => _selectSearchResult(result),
                          );
                        },
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onPressed();
      },
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: context.isDark
              ? const Color(0xFF1A1A3E).withOpacity(0.8)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: context.isDark
                ? Colors.white.withOpacity(0.1)
                : const Color(0xFFE8ECFF),
          ),
          boxShadow: [
            BoxShadow(
              color: context.isDark
                  ? Colors.black.withOpacity(0.3)
                  : const Color(0xFF6B73FF).withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
        ),
      ),
    );
  }

  Widget _buildLoadingWidget() {
    return ColoredBox(
      color: context.isDark ? const Color(0xFF1A1A3E) : Colors.white,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFFF6B9D).withOpacity(0.2),
                    const Color(0xFF6B73FF).withOpacity(0.2),
                  ],
                ),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFFFF6B9D),
                  strokeWidth: 3,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Loading map...',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: context.color.onSurface.withOpacity(0.7),
              ),
            ),
            if (locationError != null) ...[
              const SizedBox(height: 8),
              Text(
                locationError!,
                style: TextStyle(fontSize: 12, color: Colors.orange.shade600),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMapWidget() {
    return MapWidget(
      key: const ValueKey('mapWidget'),
      cameraOptions: CameraOptions(
        center: Point(coordinates: Position(lng, lat)),
        zoom: 14,
      ),
      styleUri: context.isDark
          ? MapboxStyles.DARK
          : MapboxStyles.LIGHT,
      onMapCreated: _onMapCreated,
      onTapListener: _onMapTapped,
    );
  }

  Future<void> _onMapCreated(MapboxMap mapboxMap) async {
    setState(() {
      this.mapboxMap = mapboxMap;
    });

    // Create annotation manager
    annotationManager = await mapboxMap.annotations
        .createPointAnnotationManager();

    // Enable location component
    await mapboxMap.location.updateSettings(
      LocationComponentSettings(
        enabled: true,
        pulsingEnabled: true,
        showAccuracyRing: true,
      ),
    );

    // Load your custom marker from assets
    final bytes = await rootBundle.load(MediaRes.locationMarker);
    final imageBytes = bytes.buffer.asUint8List();

    // Get actual dimensions of the PNG
    final codec = await ui.instantiateImageCodec(imageBytes);
    final frame = await codec.getNextFrame();
    final img = frame.image;

    final mbxImage = MbxImage(
      width: img.width,
      height: img.height,
      data: imageBytes,
    );

    await mapboxMap.style.addStyleImage(
      'location_marker',
      1,
      mbxImage,
      false,
      [],
      [],
      null,
    );

    // Add initial marker if location is selected
    if (selectedLocation != null) {
      await _addMarkerAtLocation(selectedLocation!);
    }
  }

  Future<void> _onMapTapped(MapContentGestureContext context) async {
    try {
      if (mapboxMap != null) {
        final screenCoordinate = context.touchPosition;
        final point = await mapboxMap!.coordinateForPixel(screenCoordinate);

        await HapticFeedback.lightImpact();

        // Reverse geocode the location
        final place = await LocationService.getLocationFromLatLng(
          longitude: point.coordinates.lng as double,
          latitude: point.coordinates.lat as double,
        );

        final location = LocationModel(
          longitude: point.coordinates.lng as double,
          latitude: point.coordinates.lat as double,
          place: place,
        );
        setState(() {
          selectedLocation = location;
        });

        await _addMarkerAtLocation(location);
      }
    } catch (e) {
      print('Error handling map tap: $e');
    }
  }

  Future<void> _addMarkerAtLocation(LocationModel location) async {
    try {
      if (annotationManager != null) {
        // Clear existing markers
        await annotationManager!.deleteAll();

        // Add new marker
        final point = Point(
          coordinates: Position(location.longitude, location.latitude),
        );

        await annotationManager!.create(
          PointAnnotationOptions(
            geometry: point,
            iconImage: 'location_marker',
            iconSize: 0.035,
          ),
        );
      }
    } catch (e) {
      print('Error adding marker: $e');
    }
  }
}