import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<dynamic> requestList = [];
  bool _isLoading = false;
  String? _errorMessage;
  final String baseUrl = "https://carpool-backend-uwvg.onrender.com";

  @override
  void initState() {
    super.initState();
    _fetchDriverRequests();
  }

  Future<void> _fetchDriverRequests() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final int? driverId = prefs.getInt("user_id");

      if (driverId == null) {
        setState(() {
          _errorMessage = "User session not active. Please login again.";
          _isLoading = false;
        });
        return;
      }

      final response = await http.get(
        Uri.parse('$baseUrl/rides/driver/requests?driver_id=$driverId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          requestList = data is List ? data : [];
        });
      } else {
        setState(() {
          _errorMessage = "Failed to load requests from server pipeline.";
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Network disruption occurred: ${e.toString()}";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateRequestStatus(
      dynamic requestId, String endpointAction, int index) async {
    // 3. Optimistic UI Update: Instantly remove item from view array block
    setState(() {
      requestList.removeAt(index);
    });

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/rides/request/$endpointAction'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "request_id": requestId,
        }),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Request successfully ${endpointAction}ed!"),
            backgroundColor:
                endpointAction == "accept" ? Colors.green : Colors.red,
          ),
        );
        _fetchDriverRequests(); // Silently sync down the correct state from backend queue
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text("Server verification failed during update pipeline.")),
        );
        _fetchDriverRequests(); // Re-fetch to bring back item if backend rejected transaction
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Network failure executing state change.")),
      );
      _fetchDriverRequests(); // Re-fetch to restore state array robustness
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF06224A),
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Alerts",
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            Text(
              "Manage your ride requests and notifications",
              style:
                  TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.7)),
            ),
          ],
        ),
        actions: [
          // 2. Add explicit Refresh Trigger button control inside AppBar layout structure
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _fetchDriverRequests,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(Icons.notifications_none,
                    size: 28, color: Colors.white),
                if (requestList.isNotEmpty)
                  Positioned(
                    right: 2,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                          color: Colors.red, shape: BoxShape.circle),
                      constraints:
                          const BoxConstraints(minWidth: 14, minHeight: 14),
                      child: Text(
                        "${requestList.length}",
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
              ],
            ),
          )
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchDriverRequests,
          color: const Color(0xFF06224A),
          child: _isLoading && requestList.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF06224A)))
              : _errorMessage != null
                  ? ListView(
                      padding: const EdgeInsets.all(24),
                      children: [
                        SizedBox(
                            height: MediaQuery.of(context).size.height * 0.25),
                        const Icon(Icons.error_outline,
                            size: 48, color: Colors.red),
                        const SizedBox(height: 12),
                        Text(_errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.black54)),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF06224A)),
                          onPressed: _fetchDriverRequests,
                          child: const Text("Retry Connection",
                              style: TextStyle(color: Colors.white)),
                        )
                      ],
                    )
                  : requestList.isEmpty
                      ? ListView(
                          padding: const EdgeInsets.all(24),
                          children: [
                            SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.25),
                            Icon(Icons.assignment_turned_in_outlined,
                                size: 54, color: Colors.grey.shade400),
                            const SizedBox(height: 12),
                            const Text(
                              "All caught up!\nNo pending rider requests found.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.grey,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.people_outline,
                                          color: Color(0xFF06224A), size: 18),
                                      const SizedBox(width: 6),
                                      Text(
                                        "RIDER REQUESTS (${requestList.length})",
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                            color: Color(0xFF06224A)),
                                      ),
                                    ],
                                  ),
                                  TextButton(
                                    onPressed: () {},
                                    child: const Row(
                                      children: [
                                        Text("View all ",
                                            style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.blue)),
                                        Icon(Icons.arrow_forward_ios,
                                            size: 10, color: Colors.blue),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ),
                            Expanded(
                              child: ListView.builder(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                itemCount: requestList.length,
                                itemBuilder: (context, index) {
                                  final item = requestList[index];
                                  return _buildRiderRequestCard(item, index);
                                },
                              ),
                            ),
                          ],
                        ),
        ),
      ),
    );
  }

  Widget _buildRiderRequestCard(dynamic data, int index) {
    // 4. Debug print parameters statement block to evaluate current raw payload structures
    print("Backend Data Packet for Card Insertion Index [$index]: $data");

    // Dynamic bindings with strict system template fallbacks if router skips keys
    final String riderName =
        data['passenger_name'] ?? data['name'] ?? 'Rider Profile';
    final String riderRole = data['passenger_role'] ?? 'Corporate Employee';
    final String riderDept = data['passenger_dept'] ?? 'Tech Division';
    final double rating =
        double.tryParse(data['rating']?.toString() ?? '4.9') ?? 4.9;
    final int totalRides =
        int.tryParse(data['total_rides']?.toString() ?? '128') ?? 128;

    final String pickup = data['pickup_address'] ?? 'Alpha 1, Greater Noida';
    final String drop =
        data['destination_address'] ?? 'STMicroelectronics, Noida';
    final String scheduledTime = data['scheduled_time'] ?? '08:25 AM';
    final int allocatedSeats =
        int.tryParse(data['seats_requested']?.toString() ?? '2') ?? 2;

    // Using message string as custom note fallback if custom notes aren't bound in router schema
    final String userNote = data['message'] ??
        data['notes'] ??
        'Hi! I work in the same shift. Please let me know.';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.01),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.blue.shade50,
                      child: Text(riderName.isNotEmpty ? riderName[0] : 'U',
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF06224A))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(riderName,
                                  style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87)),
                              const SizedBox(width: 4),
                              const Icon(Icons.person_pin_circle,
                                  size: 14, color: Colors.pinkAccent),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text("$riderRole • $riderDept",
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.grey)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.star,
                                  color: Colors.amber, size: 14),
                              const SizedBox(width: 2),
                              Text("$rating ",
                                  style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold)),
                              Text("($totalRides rides)",
                                  style: const TextStyle(
                                      fontSize: 11, color: Colors.black54)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(4)),
                          child: Text("$allocatedSeats Seats",
                              style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.green.shade800,
                                  fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(height: 6),
                        Text(scheduledTime,
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87)),
                        const Text("2.1 km away",
                            style: TextStyle(fontSize: 10, color: Colors.grey)),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 12),

                // Timeline Points
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        const Icon(Icons.circle, size: 8, color: Colors.green),
                        Container(
                            width: 1, height: 28, color: Colors.grey.shade300),
                        const Icon(Icons.location_on,
                            size: 12, color: Colors.red),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(pickup,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.black87)),
                          const SizedBox(height: 18),
                          Text(drop,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.black54)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // User Message Note Box Container
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(
                    userNote,
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade800,
                        fontStyle: FontStyle.italic),
                  ),
                ),
              ],
            ),
          ),

          // Action Buttons panel
          Container(
            padding: const EdgeInsets.only(left: 14, right: 14, bottom: 14),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.redAccent),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () =>
                        _updateRequestStatus(data['id'], "reject", index),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.close, size: 16, color: Colors.redAccent),
                        SizedBox(width: 4),
                        Text("Decline",
                            style: TextStyle(
                                color: Colors.redAccent,
                                fontSize: 13,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF06224A),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                    onPressed: () =>
                        _updateRequestStatus(data['id'], "accept", index),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check, size: 16, color: Colors.white),
                        SizedBox(width: 4),
                        Text("Accept",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
