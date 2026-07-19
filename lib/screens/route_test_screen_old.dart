import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

class RouteTestScreen extends StatefulWidget {
  final String initialPhase;

  const RouteTestScreen({
    super.key,
    required this.initialPhase,
  });

  @override
  State<RouteTestScreen> createState() => _RouteTestScreenState();
}

class _RouteTestScreenState extends State<RouteTestScreen> {
  final MapController _mapController = MapController();

  final TextEditingController pickupController = TextEditingController();
  final TextEditingController destinationController = TextEditingController();

  final LatLng stOfficeLocation = const LatLng(28.487715, 77.490685);
  LatLng? selectedPickupLocation;
  LatLng? selectedDestinationLocation;
  LatLng? currentLocation;

  List<LatLng> routePoints = [];
  String distance = "0 km";
  String eta = "0 mins";
  bool isLoading = false;
  bool showRideCards = false; // Rides panel control karne ke liye

  final Map<String, LatLng> popularLocations = {
    "Pari Chowk, Greater Noida": const LatLng(28.4636, 77.5115),
    "Botanical Garden Metro Station": const LatLng(28.5644, 77.3344),
    "Noida Sector 62": const LatLng(28.6214, 77.3711),
    "Advant Navis Business Park": const LatLng(28.5412, 77.4042),
    "Knowledge Park II": const LatLng(28.4682, 77.4944),
    "Jaguar Chowk": const LatLng(28.4855, 77.5122),
    "Alpha 1 Commercial Belt": const LatLng(28.4812, 77.5085),
    "Gaur City Mall": const LatLng(28.6084, 77.4302),
  };

  @override
  void initState() {
    super.initState();

    if (widget.initialPhase == "MORNING") {
      selectedDestinationLocation = stOfficeLocation;
      destinationController.text = "ST Microelectronics Office";
    } else {
      selectedPickupLocation = stOfficeLocation;
      pickupController.text = "ST Microelectronics Office";
    }

    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    currentLocation = LatLng(
      position.latitude,
      position.longitude,
    );

    popularLocations.removeWhere(
      (key, value) => key.contains("Current Location"),
    );

    popularLocations["📍 Current Location"] = currentLocation!;
    setState(() {
      if (widget.initialPhase == "MORNING") {
        selectedPickupLocation = currentLocation;
        pickupController.text = "Current Location";
      } else {
        selectedDestinationLocation = currentLocation;
        destinationController.text = "Current Location";
      }
    });

    if (selectedPickupLocation != null && selectedDestinationLocation != null) {
      await _fetchDirections();
    }
  }

  @override
  void dispose() {
    pickupController.dispose();
    destinationController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _fetchDirections() async {
    if (selectedPickupLocation == null || selectedDestinationLocation == null) {
      return;
    }

    final distanceKm = const Distance().as(
      LengthUnit.Kilometer,
      selectedPickupLocation!,
      selectedDestinationLocation!,
    );

    final etaMinutes = ((distanceKm / 30) * 60).round();

    setState(() {
      distance = "${distanceKm.toStringAsFixed(1)} km";
      eta = "$etaMinutes mins";
      // Route line fix: Map par direct path draw ho jayega bina kisi API dependency ke
      routePoints = [selectedPickupLocation!, selectedDestinationLocation!];
      isLoading = false;
    });
  }

  void _showLocationSelector(bool isPickup) {
    if (widget.initialPhase == "MORNING" && !isPickup) return;
    if (widget.initialPhase == "EVENING" && isPickup) return;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final locations = popularLocations.entries.toList();
        locations.sort((a, b) {
          if (a.key.contains("Current Location")) return -1;
          if (b.key.contains("Current Location")) return 1;
          return 0;
        });
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isPickup ? "Select Pickup Location" : "Select Destination",
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF03234B)),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView(
                  children: locations.map((entry) {
                    return ListTile(
                      leading: Icon(
                          entry.key.contains("Current Location")
                              ? Icons.my_location
                              : Icons.location_on,
                          color: const Color(0xFF03234B)),
                      title: Text(entry.key),
                      onTap: () async {
                        setState(() {
                          if (isPickup) {
                            selectedPickupLocation = entry.value;
                            pickupController.text = entry.key;
                          } else {
                            selectedDestinationLocation = entry.value;
                            destinationController.text = entry.key;
                          }
                          showRideCards =
                              false; // Nayi location par cards reset
                        });

                        _mapController.move(entry.value, 13);
                        Navigator.pop(context);

                        if (selectedPickupLocation != null &&
                            selectedDestinationLocation != null) {
                          await _fetchDirections();
                        }
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Dummy rides widget generator for presentation
  Widget _buildRideCard(String name, String dept, String time, String car) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF03234B),
          child: Text(name[0], style: const TextStyle(color: Colors.white)),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(time,
                style: const TextStyle(
                    color: Colors.green,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
          ],
        ),
        subtitle:
            Text("$dept • $car", style: const TextStyle(color: Colors.grey)),
        trailing: const Icon(Icons.arrow_forward_ios,
            size: 16, color: Color(0xFF03234B)),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Request sent to $name!")),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Route Engine",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: const Color(0xFF03234B),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () => _showLocationSelector(true),
                    child: AbsorbPointer(
                      child: TextField(
                        controller: pickupController,
                        readOnly: true,
                        decoration: InputDecoration(
                          hintText: "Pickup Location",
                          prefixIcon: const Icon(Icons.my_location,
                              color: Color(0xFF03234B)),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => _showLocationSelector(false),
                    child: AbsorbPointer(
                      child: TextField(
                        controller: destinationController,
                        readOnly: true,
                        decoration: InputDecoration(
                          hintText: "Destination",
                          prefixIcon: const Icon(Icons.location_on,
                              color: Color(0xFF03234B)),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: stOfficeLocation,
                        initialZoom: 12,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.example.carpool_app',
                        ),
                        if (routePoints.isNotEmpty)
                          PolylineLayer(
                            polylines: [
                              Polyline(
                                points: routePoints,
                                strokeWidth: 5.0,
                                color: const Color(0xFF03234B),
                              ),
                            ],
                          ),
                        MarkerLayer(
                          markers: [
                            if (selectedPickupLocation != null)
                              Marker(
                                point: selectedPickupLocation!,
                                width: 40,
                                height: 40,
                                child: const Icon(Icons.my_location,
                                    color: Colors.blue, size: 30),
                              ),
                            if (selectedDestinationLocation != null)
                              Marker(
                                point: selectedDestinationLocation!,
                                width: 40,
                                height: 40,
                                child: const Icon(Icons.location_on,
                                    color: Colors.red, size: 35),
                              ),
                          ],
                        ),
                      ],
                    ),
                    if (isLoading)
                      Container(
                        color: Colors.black26,
                        child: const Center(
                          child: CircularProgressIndicator(
                              color: Color(0xFF03234B)),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Dynamic Bottom Section (Switches between Distance/ETA and Ride Cards)
            Padding(
              padding: const EdgeInsets.all(16),
              child: AnimatedSize(
                duration: const Duration(milliseconds: 300),
                child: showRideCards
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Available Rides",
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF03234B))),
                          const SizedBox(height: 10),
                          _buildRideCard("Amit Sharma", "DTIT", "5 min away",
                              "Swift Dzire"),
                          _buildRideCard(
                              "Rahul Verma", "Embedded", "8 min away", "i20"),
                          _buildRideCard(
                              "Priya Singh", "HR", "10 min away", "Nexon"),
                          const SizedBox(height: 5),
                          TextButton(
                            onPressed: () =>
                                setState(() => showRideCards = false),
                            child: const Center(
                                child: Text("Back to Details",
                                    style:
                                        TextStyle(color: Color(0xFF03234B)))),
                          )
                        ],
                      )
                    : Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    children: [
                                      const Text("Distance",
                                          style: TextStyle(color: Colors.grey)),
                                      const SizedBox(height: 8),
                                      Text(distance,
                                          style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF03234B))),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    children: [
                                      const Text("ETA",
                                          style: TextStyle(color: Colors.grey)),
                                      const SizedBox(height: 8),
                                      Text(eta,
                                          style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF03234B))),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              onPressed: () {
                                if (selectedPickupLocation != null &&
                                    selectedDestinationLocation != null) {
                                  setState(() => showRideCards = true);
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            "Please select both locations first")),
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF03234B),
                              ),
                              child: const Text(
                                "Find Rides",
                                style: TextStyle(
                                    color: Colors.white, fontSize: 16),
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
    );
  }
}
