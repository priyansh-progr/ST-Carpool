import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'main_navigation_screen.dart';

// Architecture Dependencies Injected Cleanly
import '../services/ola_maps_service.dart';
import '../widgets/smart_autocomplete_dropdown.dart';

class RouteTestScreen extends StatefulWidget {
  final String initialPhase;
  const RouteTestScreen({super.key, required this.initialPhase});

  @override
  State<RouteTestScreen> createState() => _RouteTestScreenState();
}

class _RouteTestScreenState extends State<RouteTestScreen>
    with TickerProviderStateMixin {
  final MapController _mapController = MapController();
  late final PageController _pageController;

  // Global Service Invocation
  final OlaMapsService _olaService = OlaMapsService();

  final LatLng _stOfficeLocation = const LatLng(28.487715, 77.490685);
  LatLng? _selectedPickup;
  LatLng? _selectedDest;

  String _pickupAddressStr = "";
  String _destAddressStr = "";

  List<LatLng> _routePoints = [];
  bool _isLoading = false;
  bool _showVehicleSelector = false;

  // Track if map is being dragged to show visual feedback or prevent double hits
  bool _isDragging = false;

  AnimationController? _carAnimationController;
  LatLng _animatedCarPosition = const LatLng(28.487715, 77.490685);
  double _vehicleAngle = 0.0;

  String _distanceStr = "0.0 km";
  String _durationStr = "0 mins";

  final List<Map<String, dynamic>> _vehicleSkinList = [
    {
      "id": "blue",
      "name": "Blue Racer",
      "asset": "assets/images/bluecar.png",
      "icon": Icons.navigation,
      "color": 0xFF2196F3
    },
    {
      "id": "red",
      "name": "Crimson Bolt",
      "asset": "assets/images/redcar.png",
      "icon": Icons.directions_car,
      "color": 0xFFE53935
    },
    {
      "id": "green",
      "name": "Eco Hybrid",
      "asset": "assets/images/greencar.png",
      "icon": Icons.local_taxi,
      "color": 0xFF4CAF50
    },
    {
      "id": "white",
      "name": "Ghost Pearl",
      "asset": "assets/images/whitecar.png",
      "icon": Icons.car_repair,
      "color": 0xFF90A4AE
    },
    {
      "id": "black",
      "name": "Shadow Stealth",
      "asset": "assets/images/blackcar.png",
      "icon": Icons.electric_car,
      "color": 0xFF212121
    },
    {
      "id": "arrow",
      "name": "Vector Arrow",
      "asset": "assets/images/arrow.png",
      "icon": Icons.navigation,
      "color": 0xFFFFB300
    },
  ];
  int _selectedSkinIndex = 1;

  @override
  void initState() {
    super.initState();
    _pageController =
        PageController(initialPage: _selectedSkinIndex, viewportFraction: 0.22);
    _enforceBusinessRules();
    _determinePosition();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _carAnimationController?.dispose();
    super.dispose();
  }

  void _enforceBusinessRules() {
    if (widget.initialPhase == "MORNING") {
      _selectedDest = _stOfficeLocation;
      _destAddressStr = "ST Microelectronics Office, Greater Noida";
    } else {
      _selectedPickup = _stOfficeLocation;
      _pickupAddressStr = "ST Microelectronics Office, Greater Noida";
    }
  }

  void _executeGlobalRouteSwap(SavedRouteData freshRoute) {
    setState(() {
      _selectedPickup = freshRoute.pickupCoords;
      _selectedDest = freshRoute.destCoords;
      _pickupAddressStr = freshRoute.pickupAddress;
      _destAddressStr = freshRoute.destAddress;
    });
    _getOlaRouteMatrix();
  }

  double _calculateBearing(LatLng start, LatLng end) {
    double lat1 = start.latitude * math.pi / 180;
    double lon1 = start.longitude * math.pi / 180;
    double lat2 = end.latitude * math.pi / 180;
    double lon2 = end.longitude * math.pi / 180;
    double dLon = lon2 - lon1;

    double y = math.sin(dLon) * math.cos(lat2);
    double x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
    double radians = math.atan2(y, x);
    return (radians * 180 / math.pi + 360) % 360;
  }

  LatLng _interpolatePoints(LatLng p1, LatLng p2, double t) {
    double lat = p1.latitude + (p2.latitude - p1.latitude) * t;
    double lng = p1.longitude + (p2.longitude - p1.longitude) * t;
    return LatLng(lat, lng);
  }

  void _animatedMapMove(LatLng destCenter, double destZoom) {
    final latTween = Tween<double>(
        begin: _mapController.camera.center.latitude, end: destCenter.latitude);
    final lngTween = Tween<double>(
        begin: _mapController.camera.center.longitude,
        end: destCenter.longitude);
    final zoomTween =
        Tween<double>(begin: _mapController.camera.zoom, end: destZoom);

    final animationController =
        AnimationController(duration: const Duration(seconds: 3), vsync: this);
    final animation = CurvedAnimation(
        parent: animationController, curve: Curves.easeInOutCubic);

    animationController.addListener(() {
      if (mounted) {
        _mapController.move(
          LatLng(latTween.evaluate(animation), lngTween.evaluate(animation)),
          zoomTween.evaluate(animation),
        );
      }
    });

    animationController.forward().then((_) => animationController.dispose());
  }

  Future<void> _reverseGeocodeOla(LatLng position,
      {bool isInitFetch = false}) async {
    if (!isInitFetch) setState(() => _isLoading = true);

    try {
      final String readableAddress = await _olaService.reverseGeocode(
        position.latitude,
        position.longitude,
      );

      setState(() {
        if (widget.initialPhase == "MORNING") {
          _selectedPickup = position;
          _pickupAddressStr = readableAddress;
        } else {
          _selectedDest = position;
          _destAddressStr = readableAddress;
        }
      });
      if (!isInitFetch) _getOlaRouteMatrix();
    } catch (e) {
      debugPrint("Ola Reverse Geocode failure sequence: $e");
    } finally {
      if (!isInitFetch) setState(() => _isLoading = false);
    }
  }

  Future<void> _getOlaRouteMatrix() async {
    print("========== _getOlaRouteMatrix CALLED ==========");
    if (_selectedPickup == null || _selectedDest == null) return;

    setState(() => _isLoading = true);

    try {
      debugPrint(
          "PICKUP => ${_selectedPickup!.latitude}, ${_selectedPickup!.longitude}");
      debugPrint(
          "DEST => ${_selectedDest!.latitude}, ${_selectedDest!.longitude}");
      final directions = await _olaService.getDirections(
        origin: _selectedPickup!,
        destination: _selectedDest!,
      );
      print("Directions Result = $directions");

      if (directions != null) {
        final String encodedPolyline = directions['polyline_points'] ?? "";
        List<LatLng> decodedPoints = _decodePolyline(encodedPolyline);

        if (decodedPoints.isNotEmpty) {
          decodedPoints.insert(0, _selectedPickup!);
          decodedPoints.add(_selectedDest!);
        }

        setState(() {
          _routePoints = decodedPoints;
          _distanceStr = directions['distance'] ?? "0.0 km";
          _durationStr = directions['duration'] ?? "0 mins";

          if (_routePoints.isNotEmpty) {
            _animatedCarPosition = _routePoints.first;
            if (_routePoints.length > 1) {
              _vehicleAngle =
                  _calculateBearing(_routePoints[0], _routePoints[1]);
            }
          }
        });

        if (_routePoints.isNotEmpty) {
          _animatedMapMove(_selectedPickup!, 16.5);
        }
        _startCarAnimation();
      }
    } catch (e) {
      debugPrint("Ola Directions pipeline handling error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  List<LatLng> _decodePolyline(String str) {
    List<LatLng> coordinates = [];
    int index = 0, len = str.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = str.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = str.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      coordinates.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return coordinates;
  }

  void _startCarAnimation() {
    if (_routePoints.length < 2) return;
    _carAnimationController?.dispose();

    _carAnimationController = AnimationController(
        vsync: this,
        duration: Duration(
            seconds: (_routePoints.length * 2.5).clamp(20, 60).round()));

    final CurvedAnimation curvedAnimation = CurvedAnimation(
      parent: _carAnimationController!,
      curve: Curves.easeInOutCubic,
    );

    final animation =
        Tween<double>(begin: 0.0, end: (_routePoints.length - 1).toDouble())
            .animate(curvedAnimation);

    animation.addListener(() {
      if (mounted && _routePoints.isNotEmpty) {
        double globalValue = animation.value;
        int index = globalValue.floor();
        double localRatio = globalValue - index;

        if (index >= _routePoints.length - 1) {
          index = _routePoints.length - 2;
          localRatio = 1.0;
        }

        LatLng currentSegmentStart = _routePoints[index];
        LatLng currentSegmentEnd = _routePoints[index + 1];

        setState(() {
          _animatedCarPosition = _interpolatePoints(
              currentSegmentStart, currentSegmentEnd, localRatio);

          _vehicleAngle =
              _calculateBearing(currentSegmentStart, currentSegmentEnd);

          _mapController.move(_animatedCarPosition, _mapController.camera.zoom);
        });
      }
    });

    _carAnimationController!.forward();
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    Position position = await Geolocator.getCurrentPosition();
    LatLng currentLatLng = LatLng(position.latitude, position.longitude);

    await _reverseGeocodeOla(currentLatLng, isInitFetch: true);

    _animatedMapMove(currentLatLng, 16.5);
    _getOlaRouteMatrix();
  }

  @override
  Widget build(BuildContext context) {
    final bool isMorning = widget.initialPhase == "MORNING";
    final activeVehicle = _vehicleSkinList[_selectedSkinIndex];
    final Color currentVehicleColor = Color(activeVehicle["color"]!);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (isMorning)
                    SmartAutocompleteDropdown(
                      initialText: _pickupAddressStr.isNotEmpty
                          ? _pickupAddressStr
                          : null,
                      hintText: "Enter Pickup Location",
                      onLocationSelected: (locationMap) {
                        setState(() {
                          _selectedPickup = LatLng(
                            double.parse(locationMap['lat'].toString()),
                            double.parse(locationMap['lng'].toString()),
                          );
                          _pickupAddressStr = locationMap['description'] ?? "";
                        });
                        _getOlaRouteMatrix();
                      },
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.my_location, color: Colors.grey),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _pickupAddressStr.isNotEmpty
                                  ? _pickupAddressStr
                                  : "ST Microelectronics Office, Greater Noida",
                              style: TextStyle(
                                  color: Colors.grey[700], fontSize: 14),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  if (!isMorning)
                    SmartAutocompleteDropdown(
                      initialText:
                          _destAddressStr.isNotEmpty ? _destAddressStr : null,
                      hintText: "Enter Destination Location",
                      onLocationSelected: (locationMap) {
                        setState(() {
                          _selectedDest = LatLng(
                            double.parse(locationMap['lat'].toString()),
                            double.parse(locationMap['lng'].toString()),
                          );
                          _destAddressStr = locationMap['description'] ?? "";
                        });
                        _getOlaRouteMatrix();
                      },
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on, color: Colors.grey),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _destAddressStr.isNotEmpty
                                  ? _destAddressStr
                                  : "ST Microelectronics Office, Greater Noida",
                              style: TextStyle(
                                  color: Colors.grey[700], fontSize: 14),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _stOfficeLocation,
                      initialZoom: 16.5,
                      // 🔴 Fix: Triggered when map drag/pan is in progress or completed
                      onPositionChanged: (position, hasGesture) {
                        if (!hasGesture || position.center == null) return;
                        if (_isDragging) return;
                        _isDragging = true;
                        Future.delayed(const Duration(milliseconds: 500), () {
                          _reverseGeocodeOla(position.center!);
                          _isDragging = false;
                        });
                      },
                    ),
                    children: [
                      TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.st.carpool'),
                      if (_routePoints.isNotEmpty)
                        PolylineLayer(polylines: [
                          Polyline(
                              points: _routePoints,
                              strokeWidth: 5.5,
                              color: Colors.blue.withOpacity(0.85))
                        ]),
                      MarkerLayer(markers: [
                        if (_selectedPickup != null)
                          Marker(
                              point: _selectedPickup!,
                              width: 40,
                              height: 40,
                              child: const Icon(Icons.my_location,
                                  color: Colors.blue, size: 32)),
                        if (_selectedDest != null)
                          Marker(
                              point: _selectedDest!,
                              width: 40,
                              height: 40,
                              child: const Icon(Icons.location_on,
                                  color: Colors.red, size: 36)),
                        if (_routePoints.isNotEmpty)
                          Marker(
                              point: _animatedCarPosition,
                              width: 58,
                              height: 58,
                              child: Transform.rotate(
                                  angle: (_vehicleAngle + 180) * math.pi / 180,
                                  child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.25),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          )
                                        ],
                                      ),
                                      child: Image.asset(
                                          activeVehicle["asset"]!,
                                          fit: BoxFit.contain,
                                          errorBuilder: (_, __, ___) => Icon(
                                              activeVehicle["icon"] as IconData,
                                              color: currentVehicleColor,
                                              size: 34))))),
                      ]),
                    ],
                  ),

                  // 🎯 Center Drop Pointer Overlay (Uber-like Drag pin)
                  // Yeh user ko help karega pinpoint karne me jab map drag ho raha ho
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(
                          bottom: 35), // Pin tip adjustments
                      child: Icon(Icons.location_searching_rounded,
                          color: widget.initialPhase == "MORNING"
                              ? Colors.blue
                              : Colors.red,
                          size: 38),
                    ),
                  ),

                  if (_isLoading)
                    Positioned.fill(
                      child: Container(
                        color: Colors.black12,
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                    ),
                  if (_showVehicleSelector)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 110,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.75),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                activeVehicle["asset"]!,
                                width: 24,
                                height: 24,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => Icon(
                                    activeVehicle["icon"] as IconData,
                                    color: currentVehicleColor,
                                    size: 18),
                              ),
                              const SizedBox(width: 14),
                              Text(
                                activeVehicle["name"]!,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    letterSpacing: 0.5),
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (_showVehicleSelector)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 20,
                      child: SizedBox(
                        height: 75,
                        child: NotificationListener<ScrollNotification>(
                          onNotification: (scrollNotification) {
                            if (scrollNotification
                                is ScrollUpdateNotification) {
                              final double centerOffset =
                                  _pageController.page ??
                                      _selectedSkinIndex.toDouble();
                              final int targetIndex = centerOffset
                                  .round()
                                  .clamp(0, _vehicleSkinList.length - 1);
                              if (targetIndex != _selectedSkinIndex) {
                                setState(
                                    () => _selectedSkinIndex = targetIndex);
                              }
                            }
                            return true;
                          },
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: _vehicleSkinList.length,
                            onPageChanged: (idx) =>
                                setState(() => _selectedSkinIndex = idx),
                            itemBuilder: (context, idx) {
                              final skin = _vehicleSkinList[idx];
                              final bool isSelected = _selectedSkinIndex == idx;
                              final Color skinColor = Color(skin["color"]!);

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedSkinIndex = idx;
                                    _showVehicleSelector = false;
                                  });
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeInOut,
                                  alignment: Alignment.center,
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 4, vertical: 6),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.black.withOpacity(0.4),
                                    boxShadow: isSelected
                                        ? [
                                            BoxShadow(
                                                color:
                                                    skinColor.withOpacity(0.5),
                                                blurRadius: 10,
                                                spreadRadius: 2),
                                          ]
                                        : [],
                                    border: Border.all(
                                      color: isSelected
                                          ? skinColor
                                          : Colors.white.withOpacity(0.5),
                                      width: isSelected ? 2.5 : 1.5,
                                    ),
                                  ),
                                  child: Opacity(
                                    opacity: isSelected ? 1.0 : 0.6,
                                    child: Image.asset(
                                      skin["asset"]!,
                                      width: isSelected ? 34 : 26,
                                      height: isSelected ? 26 : 26,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, __, ___) => Icon(
                                          skin["icon"] as IconData,
                                          color: isSelected
                                              ? skinColor
                                              : Colors.white,
                                          size: 20),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    right: 16,
                    bottom: 20,
                    child: _showVehicleSelector
                        ? const SizedBox.shrink()
                        : FloatingActionButton(
                            heroTag: "skin_toggle_v8",
                            backgroundColor: Colors.white,
                            onPressed: () =>
                                setState(() => _showVehicleSelector = true),
                            child: const Icon(
                                Icons.directions_car_filled_outlined,
                                color: Color(0xFF03234B),
                                size: 26),
                          ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(children: [
                        const Text("Distance"),
                        Text(_distanceStr,
                            style: const TextStyle(fontWeight: FontWeight.bold))
                      ]),
                      Column(children: [
                        const Text("ETA"),
                        Text(_durationStr,
                            style: const TextStyle(fontWeight: FontWeight.bold))
                      ]),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF03234B)),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MainNavigationScreen(
                              initialPhase: widget.initialPhase,
                              onGlobalSwapExecuted: _executeGlobalRouteSwap,
                              initialRoute: SavedRouteData(
                                pickupCoords: _selectedPickup,
                                destCoords: _selectedDest,
                                pickupAddress: _pickupAddressStr,
                                destAddress: _destAddressStr,
                              ),
                            ),
                          ),
                        );
                      },
                      child: const Text("Next",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
