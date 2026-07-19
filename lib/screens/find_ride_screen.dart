import 'package:flutter/material.dart';
import 'main_navigation_screen.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class DriverRideModel {
  final String id;
  final int driverId;
  final String name;
  final String dept;
  final String eta;
  final String carName;
  final String carNo;
  final int emptySeats;
  final String carColor;
  final bool isDummy;
  final double rating;

  DriverRideModel({
    required this.id,
    required this.driverId,
    required this.name,
    required this.dept,
    required this.eta,
    required this.carName,
    required this.carNo,
    required this.emptySeats,
    required this.carColor,
    this.isDummy = false,
    this.rating = 4.8,
  });

  factory DriverRideModel.fromJson(Map<String, dynamic> json) {
    return DriverRideModel(
      id: json['id'].toString(),
      driverId: int.tryParse(json['driver_id'].toString()) ?? 0,
      name: json['driver_name'] ?? json['name'] ?? 'Driver',
      dept: json['pickup_address'] ?? 'Corporate Route',
      eta: json['scheduled_time'] ?? 'Scheduled',
      carName: json['destination_address'] ?? 'Route Drop',
      carNo: json['car_no'] ?? json['carNo'] ?? 'Registered',
      emptySeats: json['available_seats'] ?? json['emptySeats'] ?? 0,
      carColor: json['car_color'] ?? 'Standard',
      isDummy: false,
      rating: 4.7,
    );
  }
}

class FindRideScreen extends StatefulWidget {
  final SavedRouteData routeData;
  final Function(SavedRouteData) onRouteChanged;
  final Function(Map<String, dynamic>) onBookingTriggered;

  const FindRideScreen({
    super.key,
    required this.routeData,
    required this.onRouteChanged,
    required this.onBookingTriggered,
  });

  @override
  State<FindRideScreen> createState() => _FindRideScreenState();
}

class _FindRideScreenState extends State<FindRideScreen> {
  List<DriverRideModel> liveDriversList = [];
  List<DriverRideModel> dummyDriversList = [];
  bool _isLoading = false;
  final String baseUrl = "https://carpool-backend-uwvg.onrender.com";

  @override
  void initState() {
    super.initState();
    _fetchRides();
  }

  Future<void> _fetchRides() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final response = await http.get(Uri.parse('$baseUrl/rides'));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        liveDriversList =
            data.map((json) => DriverRideModel.fromJson(json)).toList();
      } else {
        liveDriversList = [];
      }
    } catch (e) {
      liveDriversList = [];
    } finally {
      _generateDummyRidesIfNeeded();
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _generateDummyRidesIfNeeded() {
    dummyDriversList.clear();
    if (liveDriversList.length <= 1) {
      String userPickup = widget.routeData.pickupAddress.isEmpty
          ? "Alpha 1, Greater Noida"
          : widget.routeData.pickupAddress;
      if (userPickup.length > 28)
        userPickup = "${userPickup.substring(0, 25)}...";

      String userDest = widget.routeData.destAddress.isEmpty
          ? "STMicroelectronics, Noida"
          : widget.routeData.destAddress;
      if (userDest.length > 28) userDest = "${userDest.substring(0, 25)}...";

      dummyDriversList.add(
        DriverRideModel(
          id: "dummy_1",
          driverId: 901,
          name: "Jyoti Pundir",
          dept: userPickup,
          eta: "08:40 AM (15 min diff)",
          carName: userDest,
          carNo: "UP16-BF-8890",
          emptySeats: 2,
          carColor: "SUV",
          isDummy: true,
          rating: 5.0,
        ),
      );

      dummyDriversList.add(
        DriverRideModel(
          id: "dummy_2",
          driverId: 902,
          name: "Priya Verma",
          dept: userPickup,
          eta: "08:50 AM (20 min diff)",
          carName: userDest,
          carNo: "DL3C-AW-1234",
          emptySeats: 3,
          carColor: "Sedan",
          isDummy: true,
          rating: 4.2,
        ),
      );
    }
  }

  Future<void> _bookRideBackend(DriverRideModel d) async {
    if (d.isDummy) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              "Demo Alert: Seat successfully requested for suggested ride with ${d.name}!"),
          backgroundColor: Colors.indigo,
        ),
      );
      return;
    }

    try {
      final int parsedRideId = int.tryParse(d.id) ?? 0;
      final prefs = await SharedPreferences.getInstance();
      final int? passengerId = prefs.getInt("user_id");

      if (passengerId == null) {
        throw Exception("User not logged in.");
      }

      final response = await http.post(
        Uri.parse('$baseUrl/rides/request'),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "ride_id": parsedRideId,
          "driver_id": d.driverId,
          "passenger_id": passengerId,
        }),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                "Ride request created! Alert pushed to ${d.name}'s system queue."),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Failed to book ride on server pipeline."),
              backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      debugPrint("Book Ride Error: $e");
    }
  }

  void _showDemoSnackbar(String action, String driverName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            "Demo Action: '$action' triggered for $driverName system panel."),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int totalCount = liveDriversList.length + dummyDriversList.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF06224A),
        elevation: 0,
        leading: const Icon(Icons.menu, color: Colors.white),
        title: const Text("Find Ride",
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.white),
            onPressed: () {},
          )
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Premium Location Header Container
            Container(
              color: const Color(0xFF06224A),
              padding: const EdgeInsets.only(
                  left: 16, right: 16, bottom: 20, top: 4),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Column(
                      children: [
                        const Icon(Icons.circle, size: 10, color: Colors.green),
                        Container(
                            width: 1.5, height: 20, color: Colors.grey[300]),
                        const Icon(Icons.location_on,
                            size: 14, color: Colors.red),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.routeData.pickupAddress.isEmpty
                                ? "Alpha 1, Greater Noida"
                                : widget.routeData.pickupAddress,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 13, color: Colors.black87),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Divider(height: 1, color: Colors.grey[200]),
                          ),
                          Text(
                            widget.routeData.destAddress.isEmpty
                                ? "STMicroelectronics, Noida"
                                : widget.routeData.destAddress,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 13, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.swap_vert,
                          color: Color(0xFF06224A), size: 22),
                      onPressed: () {
                        final swappedRoute = SavedRouteData(
                          pickupCoords: widget.routeData.destCoords,
                          destCoords: widget.routeData.pickupCoords,
                          pickupAddress: widget.routeData.destAddress,
                          destAddress: widget.routeData.pickupAddress,
                        );
                        widget.onRouteChanged(swappedRoute);
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Filters Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("$totalCount Rides Available",
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.black54)),
                  Row(
                    children: [
                      Icon(Icons.tune, size: 16, color: Colors.blue[800]),
                      const SizedBox(width: 4),
                      Text("Filters",
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Colors.blue[800])),
                    ],
                  )
                ],
              ),
            ),

            // Horizontal Badges
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: 16, bottom: 12),
              child: Row(
                children: [
                  _buildFilterBadge("Today", isSelected: true),
                  _buildFilterBadge("ETA"),
                  _buildFilterBadge("Route Match"),
                  _buildFilterBadge("Seats"),
                ],
              ),
            ),

            // Drivers List View with Live vs Suggested Sections
            Expanded(
              child: _isLoading
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFF06224A)))
                  : RefreshIndicator(
                      onRefresh: _fetchRides,
                      color: const Color(0xFF06224A),
                      child: liveDriversList.isEmpty && dummyDriversList.isEmpty
                          ? const Center(
                              child: Text("No rides available at the moment."))
                          : ListView(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              children: [
                                if (liveDriversList.isNotEmpty) ...[
                                  const Padding(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 8.0),
                                    child: Row(
                                      children: [
                                        Icon(Icons.online_prediction,
                                            color: Colors.green, size: 18),
                                        SizedBox(width: 6),
                                        Text("Live Backend Rides",
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                                color: Colors.black87)),
                                      ],
                                    ),
                                  ),
                                  ...liveDriversList
                                      .map((d) => _buildRideCard(d)),
                                ],
                                if (dummyDriversList.isNotEmpty) ...[
                                  const Padding(
                                    padding:
                                        EdgeInsets.only(top: 16.0, bottom: 8.0),
                                    child: Row(
                                      children: [
                                        Icon(Icons.auto_awesome,
                                            color: Colors.indigo, size: 18),
                                        SizedBox(width: 6),
                                        Text("Suggested Rides",
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                                color: Colors.black87)),
                                      ],
                                    ),
                                  ),
                                  ...dummyDriversList
                                      .map((d) => _buildRideCard(d)),
                                ],
                                const SizedBox(height: 24),
                              ],
                            ),
                    ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildRideCard(DriverRideModel d) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.01),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor:
                          d.isDummy ? Colors.indigo[50] : Colors.blue[50],
                      child: Text(d.name.isNotEmpty ? d.name[0] : 'D',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: d.isDummy
                                  ? Colors.indigo[900]
                                  : const Color(0xFF06224A))),
                    ),
                    Positioned(
                      right: 1,
                      bottom: 1,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                            color: d.isDummy ? Colors.orange : Colors.green,
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: Colors.white, width: 1.5)),
                      ),
                    )
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(d.name,
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87)),
                          const SizedBox(width: 4),
                          Icon(d.isDummy ? Icons.auto_awesome : Icons.verified,
                              size: 14,
                              color: d.isDummy ? Colors.indigo : Colors.blue),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text("${d.carColor} • ${d.emptySeats} seats",
                          style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.access_time,
                              size: 12, color: Colors.blue[800]),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text("ETA: ${d.eta}",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.blue[800])),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: List.generate(5, (index) {
                        return Icon(
                          Icons.star,
                          color: index < d.rating.floor()
                              ? Colors.amber
                              : Colors.grey[300],
                          size: 13,
                        );
                      }),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                          color:
                              d.isDummy ? Colors.indigo[50] : Colors.green[50],
                          borderRadius: BorderRadius.circular(6)),
                      child: Text(d.isDummy ? "Suggested" : "92%\nReliability",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 9,
                              color: d.isDummy
                                  ? Colors.indigo[900]
                                  : Colors.green[800],
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                )
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Divider(height: 1, color: Color(0xFFEDF2F7)),
            ),
            // Operational Buttons Row
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.call,
                          size: 18, color: Colors.black54),
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      onPressed: () =>
                          _showDemoSnackbar("Call Outbound Link", d.name),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chat_bubble_outline,
                          size: 18, color: Colors.black54),
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      onPressed: () =>
                          _showDemoSnackbar("Message Pipeline", d.name),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 6,
                  children: [
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        backgroundColor: Colors.grey[100],
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6)),
                      ),
                      onPressed: () => _showDemoSnackbar(
                          "View Full Map Route Overlay", d.name),
                      child: Text("View Route",
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[800],
                              fontWeight: FontWeight.bold)),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        backgroundColor: Colors.blue[50],
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6)),
                      ),
                      onPressed: () => _showDemoSnackbar(
                          "Load Driver Profile Analytics", d.name),
                      child: const Text("Driver Profile",
                          style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF06224A),
                              fontWeight: FontWeight.bold)),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        backgroundColor: const Color(0xFF06224A),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6)),
                        elevation: 0,
                      ),
                      onPressed: () async {
                        await _bookRideBackend(d);

                        if (!d.isDummy) {
                          widget.onBookingTriggered({
                            "id":
                                "book_${DateTime.now().millisecondsSinceEpoch}",
                            "name": "User Request (To: ${d.name})",
                            "dept": "Co-Rider Stream",
                            "status": "PENDING",
                          });
                        }
                      },
                      child: const Text("Book Ride",
                          style: TextStyle(
                              fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBadge(String text, {bool isSelected = false}) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF06224A) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: isSelected ? const Color(0xFF06224A) : Colors.grey[300]!),
      ),
      child: Row(
        children: [
          Text(text,
              style: TextStyle(
                  fontSize: 12,
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.normal)),
          const SizedBox(width: 4),
          Icon(Icons.keyboard_arrow_down,
              size: 14, color: isSelected ? Colors.white : Colors.black54),
        ],
      ),
    );
  }
}
