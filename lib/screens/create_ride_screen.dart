import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/smart_autocomplete_dropdown.dart';
import 'main_navigation_screen.dart';

class CreateRideScreen extends StatefulWidget {
  final SavedRouteData routeData;
  final Function(SavedRouteData) onRouteChanged;

  const CreateRideScreen({
    super.key,
    required this.routeData,
    required this.onRouteChanged,
  });

  @override
  State<CreateRideScreen> createState() => _CreateRideScreenState();
}

class _CreateRideScreenState extends State<CreateRideScreen> {
  static const String _statePersistenceKey = 'create_ride_screen_state';

  late SavedRouteData _currentRoute;

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  double _allowedDelayMins = 10.0;
  int _availableSeats = 1;

  bool _autoAcceptEnabled = false;
  bool _isRecurringWeekly = false;
  bool _isPublishing = false;

  bool _womenOnlyEnabled = false;
  bool _acEnabled = true;
  bool _musicEnabled = true;
  bool _noSmokingEnabled = true;

  // Profile Vehicles State Matrix
  List<Map<String, dynamic>> _userVehicles = [];
  Map<String, dynamic>? _selectedVehicle;
  int _maxSeatsAllowed = 4;

  // State control for Active Ride Booking flow view replacement
  bool _hasActivePublishedRide = false;
  String? _publishedRideId;
  String _currentDriverName = "Arjun Gupta";

  // Real-time Production Requests Engine Parameters
  List<dynamic> _realtimeRequests = [];
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _currentRoute = SavedRouteData(
      pickupAddress: widget.routeData.pickupAddress,
      destAddress: widget.routeData.destAddress,
      pickupCoords: widget.routeData.pickupCoords,
      destCoords: widget.routeData.destCoords,
    );
    _loadUserVehicles().then((_) => _loadPersistedFormState());
    _fetchDriverProfileName();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  void _startRequestPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_hasActivePublishedRide && mounted) {
        _syncLiveServerRequests();
      }
    });
  }

  Future<void> _syncLiveServerRequests() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final int? driverId = prefs.getInt("user_id");
      if (driverId == null) return;

      final response = await http.get(
        Uri.parse(
            'https://carpool-backend-uwvg.onrender.com/rides/driver/requests?driver_id=$driverId'),
      );

      if (response.statusCode == 200 && mounted) {
        final data = json.decode(response.body);
        setState(() {
          _realtimeRequests = data is List ? data : [];
        });
      }
    } catch (e) {
      log("Silent polling requests fetch sync failure: $e");
    }
  }

  Future<void> _executeRequestAction(
      dynamic requestId, String actionEndpoint, int seatDemandCount) async {
    try {
      final response = await http.put(
        Uri.parse(
            'https://carpool-backend-uwvg.onrender.com/rides/request/$actionEndpoint'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"request_id": requestId}),
      );

      if (response.statusCode >= 200 && response.statusCode < 300 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                "Request pipeline state updated successfully to $actionEndpoint!"),
            backgroundColor:
                actionEndpoint == "accept" ? Colors.green : Colors.redAccent,
          ),
        );

        setState(() {
          if (actionEndpoint == "accept") {
            // Updated dynamically locally while server completes background transactions
            _availableSeats = _availableSeats - seatDemandCount;
            if (_availableSeats < 0) _availableSeats = 0;
          }
          _realtimeRequests.removeWhere((req) => req['id'] == requestId);
        });

        _syncLiveServerRequests(); // Hard re-sync seats and payload straight from db
      }
    } catch (e) {
      log("Error performing backend request transaction execution: $e");
    }
  }

  // Merges first_name and last_name seamlessly from system persistence mapping
  Future<void> _fetchDriverProfileName() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? firstName = prefs.getString("first_name");
      final String? lastName = prefs.getString("last_name");

      if (firstName != null && firstName.isNotEmpty) {
        setState(() {
          _currentDriverName = "$firstName ${lastName ?? ''}".trim();
        });
      } else {
        final String? fallbackName = prefs.getString("user_name");
        if (fallbackName != null && fallbackName.isNotEmpty) {
          setState(() => _currentDriverName = fallbackName);
        }
      }
    } catch (_) {}
  }

  Future<void> _loadUserVehicles() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final int? driverId = prefs.getInt("user_id");

      if (driverId != null) {
        final List<dynamic> response = await Supabase.instance.client
            .from('vehicles')
            .select('id, vehicle_name, seats')
            .eq('user_id', driverId);

        if (response.isNotEmpty && mounted) {
          setState(() {
            _userVehicles = List<Map<String, dynamic>>.from(response);
            _selectedVehicle = _userVehicles.first;
            _maxSeatsAllowed =
                int.tryParse(_selectedVehicle!['seats'].toString()) ?? 4;
            _availableSeats = _maxSeatsAllowed > 3 ? 3 : _maxSeatsAllowed;
          });
        }
      }
    } catch (e) {
      log("Error fetching user active vehicles profile map: $e");
    }
  }

  Future<void> _loadPersistedFormState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? rawState = prefs.getString(_statePersistenceKey);
      if (rawState != null) {
        final Map<String, dynamic> jsonState = json.decode(rawState);
        if (mounted) {
          setState(() {
            if (widget.routeData.pickupAddress.isEmpty &&
                widget.routeData.destAddress.isEmpty &&
                jsonState['route_data'] != null) {
              final route = jsonState['route_data'];
              _currentRoute.pickupAddress = route['pickupAddress'] ?? "";
              _currentRoute.destAddress = route['destAddress'] ?? "";

              if (route['pickupLat'] != null && route['pickupLng'] != null) {
                _currentRoute.pickupCoords =
                    LatLng(route['pickupLat'], route['pickupLng']);
              }
              if (route['destLat'] != null && route['destLng'] != null) {
                _currentRoute.destCoords =
                    LatLng(route['destLat'], route['destLng']);
              }
            }
            _allowedDelayMins =
                (jsonState['allowed_delay'] as num?)?.toDouble() ?? 10.0;

            int cachedSeats = jsonState['available_seats'] as int? ?? 3;
            _availableSeats = cachedSeats <= _maxSeatsAllowed
                ? cachedSeats
                : _maxSeatsAllowed;

            _autoAcceptEnabled = jsonState['auto_accept'] ?? false;
            _isRecurringWeekly = jsonState['is_recurring'] ?? false;
          });
        }
      }
    } catch (e) {
      log("Form state caching restore failure: $e");
    }
  }

  Future<void> _persistCurrentFormState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final Map<String, dynamic> stateMap = {
        'route_data': {
          'pickupAddress': _currentRoute.pickupAddress,
          'destAddress': _currentRoute.destAddress,
          'pickupLat': _currentRoute.pickupCoords?.latitude,
          'pickupLng': _currentRoute.pickupCoords?.longitude,
          'destLat': _currentRoute.destCoords?.latitude,
          'destLng': _currentRoute.destCoords?.longitude,
        },
        'allowed_delay': _allowedDelayMins,
        'available_seats': _availableSeats,
        'auto_accept': _autoAcceptEnabled,
        'is_recurring': _isRecurringWeekly,
      };
      await prefs.setString(_statePersistenceKey, json.encode(stateMap));
    } catch (e) {
      log("Form cache generation fault: $e");
    }
  }

  Future<void> _clearPersistedState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_statePersistenceKey);
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      _persistCurrentFormState();
    }
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() => _selectedTime = picked);
      _persistCurrentFormState();
    }
  }

  Future<void> _handlePublishAction() async {
    setState(() => _isPublishing = true);
    FocusScope.of(context).unfocus();

    try {
      final String formatted24HourTime =
          "${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}:00";

      final prefs = await SharedPreferences.getInstance();
      final int? driverId = prefs.getInt("user_id");

      if (driverId == null) {
        throw Exception("User ID not found. Please login again.");
      }

      final response = await http
          .post(
            Uri.parse('https://carpool-backend-uwvg.onrender.com/rides/create'),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "driver_id": driverId,
              "pickup_address": _currentRoute.pickupAddress,
              "destination_address": _currentRoute.destAddress,
              "pickup_lat": _currentRoute.pickupCoords?.latitude,
              "pickup_lng": _currentRoute.pickupCoords?.longitude,
              "destination_lat": _currentRoute.destCoords?.latitude,
              "destination_lng": _currentRoute.destCoords?.longitude,
              "scheduled_date": DateFormat('yyyy-MM-dd').format(_selectedDate),
              "scheduled_time": formatted24HourTime,
              "available_seats": _availableSeats,
              "allowed_delay": _allowedDelayMins.round(),
              "auto_accept": _autoAcceptEnabled,
              "is_recurring": _isRecurringWeekly,
              "price": 0.0,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final Map<String, dynamic> responseBody = jsonDecode(response.body);

        await _clearPersistedState();
        widget.onRouteChanged(_currentRoute);

        if (mounted) {
          setState(() {
            _hasActivePublishedRide = true;
            _realtimeRequests.clear();
            // Robust key mapping handles response body formats safely
            _publishedRideId = (responseBody["id"] ??
                    responseBody["ride_id"] ??
                    "RIDE_${DateTime.now().millisecondsSinceEpoch}")
                .toString();
          });
          _syncLiveServerRequests();
          _startRequestPolling();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Success: Ride Published Successfully!"),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        try {
          final Map<String, dynamic> errorBody = jsonDecode(response.body);
          final String errorMessage =
              errorBody['message'] ?? "Server validation failure.";
          throw Exception(errorMessage);
        } catch (e) {
          if (e is Exception) rethrow;
          throw Exception("Server responded with code: ${response.statusCode}");
        }
      }
    } catch (e) {
      log("Data execution failure: $e");
      if (mounted) {
        final displayError = e.toString().replaceAll("Exception: ", "");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(displayError), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isPublishing = false);
    }
  }

  Widget _buildSectionHeader(
      {required int step,
      required String title,
      required String subtitle,
      required IconData icon}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF0F4C81),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "$step. $title",
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFF03234B)),
              ),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCardWrapper({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  void _showDemoNotification(String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(
              "Demo Action: '$action' panel overlay link triggered successfully.")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isFormCompleteAndValid =
        _currentRoute.pickupAddress.isNotEmpty &&
            _currentRoute.destAddress.isNotEmpty &&
            _currentRoute.pickupCoords != null &&
            _currentRoute.destCoords != null;

    final String vehicleLabel = _selectedVehicle != null
        ? _selectedVehicle!['vehicle_name'].toString()
        : "SUV (Comfort)";

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Create Ride",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            Text(
              _hasActivePublishedRide
                  ? "Manage your active ride tracker"
                  : "Offer a ride and share your route",
              style:
                  TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.8)),
            ),
          ],
        ),
        actions: [
          IconButton(
              icon: const Icon(Icons.help_outline, color: Colors.white),
              onPressed: () {}),
        ],
        backgroundColor: const Color(0xFF03234B),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isPublishing
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF03234B)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: _hasActivePublishedRide
                    ? Column(
                        key: const ValueKey("ActiveRideTrackerView"),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ═══ Premium Active Tracker Card ═══
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border:
                                  Border.all(color: const Color(0xFFE2E8F0)),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black.withOpacity(0.03),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4))
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 14),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFEBF8FF),
                                    borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(16)),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(Icons.check_circle,
                                              color: Colors.green, size: 20),
                                          const SizedBox(width: 8),
                                          Text("Ride Published ✅",
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14,
                                                  color: Colors.blue.shade900)),
                                        ],
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                            color: Colors.green.shade50,
                                            borderRadius:
                                                BorderRadius.circular(6)),
                                        child: const Row(
                                          children: [
                                            Icon(Icons.circle,
                                                size: 8, color: Colors.green),
                                            SizedBox(width: 4),
                                            Text("Scheduled",
                                                style: TextStyle(
                                                    color: Colors.green,
                                                    fontSize: 10,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(Icons.directions_car,
                                                  color: Color(0xFF03234B),
                                                  size: 20),
                                              const SizedBox(width: 8),
                                              Text(vehicleLabel,
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 15)),
                                            ],
                                          ),
                                          Text("Driver: $_currentDriverName",
                                              style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey,
                                                  fontWeight: FontWeight.w500)),
                                        ],
                                      ),
                                      const Divider(height: 24),
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Column(
                                            children: [
                                              const Icon(
                                                  Icons.radio_button_checked,
                                                  color: Colors.green,
                                                  size: 16),
                                              Container(
                                                  width: 1.5,
                                                  height: 35,
                                                  color: Colors.grey.shade300),
                                              const Icon(Icons.location_on,
                                                  color: Colors.red, size: 16),
                                            ],
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                    _currentRoute.pickupAddress,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w600)),
                                                const SizedBox(height: 22),
                                                Text(_currentRoute.destAddress,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w600)),
                                              ],
                                            ),
                                          )
                                        ],
                                      ),
                                      const Divider(height: 24),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(Icons.calendar_today,
                                                  size: 14,
                                                  color: Colors.black54),
                                              const SizedBox(width: 6),
                                              Text(
                                                  DateFormat('dd MMMM')
                                                      .format(_selectedDate),
                                                  style: const TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold)),
                                            ],
                                          ),
                                          Row(
                                            children: [
                                              const Icon(Icons.access_time,
                                                  size: 14,
                                                  color: Colors.black54),
                                              const SizedBox(width: 6),
                                              Text(
                                                  _selectedTime.format(context),
                                                  style: const TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold)),
                                            ],
                                          ),
                                          Row(
                                            children: [
                                              const Icon(Icons.event_seat,
                                                  size: 14,
                                                  color: Colors.indigo),
                                              const SizedBox(width: 6),
                                              Text(
                                                  "$_availableSeats Seats Left",
                                                  style: const TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.indigo)),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 14),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(Icons.map_outlined,
                                                  size: 14,
                                                  color: Colors.blueGrey),
                                              const SizedBox(width: 4),
                                              Text(
                                                  "${_currentRoute.pickupAddress} → ${_currentRoute.destAddress}",
                                                  style: const TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Colors.black54)),
                                            ],
                                          ),
                                          Text("ID: $_publishedRideId",
                                              style: const TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.grey)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                      color: Colors.grey.shade50,
                                      borderRadius: const BorderRadius.vertical(
                                          bottom: Radius.circular(16))),
                                  child: GridView(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      mainAxisSpacing: 8,
                                      crossAxisSpacing: 8,
                                      childAspectRatio: 3.5,
                                    ),
                                    children: [
                                      OutlinedButton.icon(
                                          icon:
                                              const Icon(Icons.edit, size: 14),
                                          label: const Text("Edit Ride",
                                              style: TextStyle(fontSize: 11)),
                                          onPressed: () =>
                                              _showDemoNotification(
                                                  "Edit Config Pipeline")),
                                      OutlinedButton.icon(
                                          icon: const Icon(Icons.map, size: 14),
                                          label: const Text("View on Map",
                                              style: TextStyle(fontSize: 11)),
                                          onPressed: () =>
                                              _showDemoNotification(
                                                  "Ola Maps Overlay")),
                                      OutlinedButton.icon(
                                          icon:
                                              const Icon(Icons.share, size: 14),
                                          label: const Text("Share Ride",
                                              style: TextStyle(fontSize: 11)),
                                          onPressed: () =>
                                              _showDemoNotification(
                                                  "Deep-Link Generation")),
                                      ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                Colors.red.shade900,
                                            foregroundColor: Colors.white,
                                            elevation: 0),
                                        icon:
                                            const Icon(Icons.cancel, size: 14),
                                        label: const Text("Cancel Ride",
                                            style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold)),
                                        onPressed: () {
                                          _pollingTimer?.cancel();
                                          setState(() {
                                            _hasActivePublishedRide = false;
                                            _publishedRideId = null;
                                            _realtimeRequests.clear();
                                          });
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                                content: Text(
                                                    "Active ride offer terminated."),
                                                backgroundColor:
                                                    Colors.redAccent),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // ═══════════════════════════════════════════════════════
                          // 🟢 Requests Received Dynamic Backend Production Stream
                          // ═══════════════════════════════════════════════════════
                          Row(
                            children: [
                              const Icon(Icons.connect_without_contact,
                                  color: Color(0xFF03234B), size: 18),
                              const SizedBox(width: 6),
                              const Text("Requests Received",
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF03234B))),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                    color: const Color(0xFF03234B),
                                    borderRadius: BorderRadius.circular(10)),
                                child: Text("${_realtimeRequests.length}",
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold)),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(Icons.sync,
                                    size: 18, color: Color(0xFF03234B)),
                                onPressed: _syncLiveServerRequests,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          if (_realtimeRequests.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: const Center(
                                child: Text("No requests yet...",
                                    style: TextStyle(
                                        color: Colors.grey,
                                        fontStyle: FontStyle.italic,
                                        fontSize: 12)),
                              ),
                            )
                          else
                            ...List.generate(_realtimeRequests.length, (index) {
                              final req = _realtimeRequests[index];
                              final String riderName = req['passenger_name'] ??
                                  req['name'] ??
                                  'Rider Profile';
                              final String riderDept = req['passenger_dept'] ??
                                  req['message'] ??
                                  'Corporate Employee';
                              final int seatsRequested = int.tryParse(
                                      req['seats_requested']?.toString() ??
                                          '1') ??
                                  1;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border:
                                      Border.all(color: Colors.grey.shade200),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 20,
                                          backgroundColor: Colors.blue.shade50,
                                          child: Text(
                                              riderName.isNotEmpty
                                                  ? riderName[0]
                                                  : 'U',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF03234B))),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(riderName,
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 13)),
                                              Text(riderDept,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                      fontSize: 11,
                                                      color: Colors.grey)),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6, vertical: 3),
                                          decoration: BoxDecoration(
                                              color: Colors.indigo.shade50,
                                              borderRadius:
                                                  BorderRadius.circular(4)),
                                          child: Text("$seatsRequested Seat",
                                              style: const TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.indigo,
                                                  fontWeight: FontWeight.bold)),
                                        )
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton(
                                            style: OutlinedButton.styleFrom(
                                                side: const BorderSide(
                                                    color: Colors.redAccent),
                                                padding: EdgeInsets.zero),
                                            onPressed: () =>
                                                _executeRequestAction(req['id'],
                                                    "reject", seatsRequested),
                                            child: const Text("Decline",
                                                style: TextStyle(
                                                    color: Colors.redAccent,
                                                    fontSize: 12)),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    const Color(0xFF03234B),
                                                foregroundColor: Colors.white,
                                                elevation: 0,
                                                padding: EdgeInsets.zero),
                                            onPressed: () =>
                                                _executeRequestAction(req['id'],
                                                    "accept", seatsRequested),
                                            child: const Text("Accept",
                                                style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                          ),
                                        )
                                      ],
                                    )
                                  ],
                                ),
                              );
                            }),

                          const SizedBox(height: 24),
                          Center(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                side:
                                    const BorderSide(color: Color(0xFF03234B)),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 24, vertical: 12),
                              ),
                              icon: const Icon(Icons.add,
                                  color: Color(0xFF03234B)),
                              label: const Text("Create Another Ride",
                                  style: TextStyle(
                                      color: Color(0xFF03234B),
                                      fontWeight: FontWeight.bold)),
                              onPressed: () {
                                _pollingTimer?.cancel();
                                setState(() {
                                  _hasActivePublishedRide = false;
                                  _publishedRideId = null;
                                  _realtimeRequests.clear();
                                  _availableSeats = _maxSeatsAllowed > 3
                                      ? 3
                                      : _maxSeatsAllowed;
                                });
                              },
                            ),
                          )
                        ],
                      )
                    : Column(
                        key: const ValueKey("FormSetupInputView"),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Set Your Route Section
                          _buildCardWrapper(
                            children: [
                              _buildSectionHeader(
                                step: 1,
                                title: "Set Your Route",
                                subtitle: "Add pickup and destination",
                                icon: Icons.alt_route_rounded,
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Column(
                                    children: [
                                      const Icon(Icons.radio_button_checked,
                                          color: Colors.green, size: 18),
                                      Container(
                                          width: 2,
                                          height: 50,
                                          color: Colors.grey.shade300),
                                      const Icon(Icons.location_on,
                                          color: Colors.red, size: 18),
                                    ],
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text("Pickup location",
                                            style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.green,
                                                fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 4),
                                        SmartAutocompleteDropdown(
                                          hintText: "Search pickup point...",
                                          initialText:
                                              _currentRoute.pickupAddress,
                                          onLocationSelected: (locationData) {
                                            setState(() {
                                              _currentRoute.pickupAddress =
                                                  locationData['description'] ??
                                                      '';
                                              if (locationData['lat'] != null &&
                                                  locationData['lng'] != null) {
                                                _currentRoute.pickupCoords =
                                                    LatLng(
                                                        (locationData['lat']
                                                                as num)
                                                            .toDouble(),
                                                        (locationData['lng']
                                                                as num)
                                                            .toDouble());
                                              }
                                            });
                                            _persistCurrentFormState();
                                          },
                                        ),
                                        const SizedBox(height: 12),
                                        const Text("Destination",
                                            style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.red,
                                                fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 4),
                                        SmartAutocompleteDropdown(
                                          hintText: "Search office campus...",
                                          initialText:
                                              _currentRoute.destAddress,
                                          onLocationSelected: (locationData) {
                                            setState(() {
                                              _currentRoute.destAddress =
                                                  locationData['description'] ??
                                                      '';
                                              if (locationData['lat'] != null &&
                                                  locationData['lng'] != null) {
                                                _currentRoute.destCoords =
                                                    LatLng(
                                                        (locationData['lat']
                                                                as num)
                                                            .toDouble(),
                                                        (locationData['lng']
                                                                as num)
                                                            .toDouble());
                                              }
                                            });
                                            _persistCurrentFormState();
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (isFormCompleteAndValid) ...[
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                      color: Colors.grey.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                          color: Colors.grey.shade200)),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(Icons.directions_car,
                                              size: 18,
                                              color: Color(0xFF03234B)),
                                          const SizedBox(width: 8),
                                          Text(
                                            "${_currentRoute.pickupAddress.isNotEmpty ? "Route Ready" : "Select Route"}",
                                            style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.grey.shade800),
                                          ),
                                        ],
                                      ),
                                      TextButton(
                                        onPressed: () {},
                                        child: const Row(
                                          children: [
                                            Text("View Full Route ",
                                                style: TextStyle(fontSize: 12)),
                                            Icon(Icons.arrow_forward_ios,
                                                size: 10),
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ]
                            ],
                          ),

                          // 2. Schedule Your Ride Section
                          _buildCardWrapper(
                            children: [
                              _buildSectionHeader(
                                step: 2,
                                title: "Schedule Your Ride",
                                subtitle: "Choose date and time for your ride",
                                icon: Icons.calendar_month_outlined,
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: _pickDate,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 10),
                                        decoration: BoxDecoration(
                                            border: Border.all(
                                                color: Colors.grey.shade300),
                                            borderRadius:
                                                BorderRadius.circular(8)),
                                        child: Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xFF0F4C81),
                                                  borderRadius:
                                                      BorderRadius.circular(6)),
                                              child: const Icon(
                                                  Icons.calendar_today,
                                                  size: 16,
                                                  color: Colors.white),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const Text("Date",
                                                      style: TextStyle(
                                                          fontSize: 10,
                                                          color: Colors.grey)),
                                                  Text(
                                                      DateFormat('dd MMM yyyy')
                                                          .format(
                                                              _selectedDate),
                                                      style: const TextStyle(
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.bold)),
                                                  Text(
                                                      DateFormat('EEEE').format(
                                                          _selectedDate),
                                                      style: const TextStyle(
                                                          fontSize: 10,
                                                          color: Colors.grey)),
                                                ],
                                              ),
                                            ),
                                            const Icon(
                                                Icons.keyboard_arrow_down,
                                                color: Colors.grey),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: InkWell(
                                      onTap: _pickTime,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 10),
                                        decoration: BoxDecoration(
                                            border: Border.all(
                                                color: Colors.grey.shade300),
                                            borderRadius:
                                                BorderRadius.circular(8)),
                                        child: Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xFF0F4C81),
                                                  borderRadius:
                                                      BorderRadius.circular(6)),
                                              child: const Icon(
                                                  Icons.access_time_filled,
                                                  size: 16,
                                                  color: Colors.white),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const Text("Time",
                                                      style: TextStyle(
                                                          fontSize: 10,
                                                          color: Colors.grey)),
                                                  Text(
                                                      _selectedTime
                                                          .format(context),
                                                      style: const TextStyle(
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.bold)),
                                                  const SizedBox(height: 12),
                                                ],
                                              ),
                                            ),
                                            const Icon(
                                                Icons.keyboard_arrow_down,
                                                color: Colors.grey),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          // 3. Vehicle & Seats Section
                          _buildCardWrapper(
                            children: [
                              _buildSectionHeader(
                                step: 3,
                                title: "Vehicle & Seats",
                                subtitle:
                                    "Add vehicle details and seat availability",
                                icon: Icons.directions_car_filled_outlined,
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 4,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                          border: Border.all(
                                              color: Colors.grey.shade300),
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<String>(
                                          value: _selectedVehicle != null
                                              ? _selectedVehicle!['id']
                                                  .toString()
                                              : 'fallback_default',
                                          isExpanded: true,
                                          icon: const Icon(
                                              Icons.keyboard_arrow_down),
                                          items: _userVehicles.isNotEmpty
                                              ? _userVehicles.map((v) {
                                                  return DropdownMenuItem<
                                                      String>(
                                                    value: v['id'].toString(),
                                                    child: Row(
                                                      children: [
                                                        const Icon(
                                                            Icons
                                                                .directions_car,
                                                            color: Colors.green,
                                                            size: 16),
                                                        const SizedBox(
                                                            width: 6),
                                                        Expanded(
                                                            child: Text(
                                                                v['vehicle_name']
                                                                    .toString(),
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                style: const TextStyle(
                                                                    fontSize:
                                                                        12,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600))),
                                                      ],
                                                    ),
                                                  );
                                                }).toList()
                                              : [
                                                  const DropdownMenuItem<
                                                      String>(
                                                    value: 'fallback_default',
                                                    child: Row(
                                                      children: [
                                                        Icon(
                                                            Icons
                                                                .directions_car,
                                                            color: Colors.green,
                                                            size: 16),
                                                        SizedBox(width: 6),
                                                        Expanded(
                                                            child: Text(
                                                                "SUV (Comfort)",
                                                                style: TextStyle(
                                                                    fontSize:
                                                                        12,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600))),
                                                      ],
                                                    ),
                                                  )
                                                ],
                                          onChanged: (val) {
                                            if (val != null &&
                                                val != 'fallback_default') {
                                              setState(() {
                                                _selectedVehicle = _userVehicles
                                                    .firstWhere((element) =>
                                                        element['id']
                                                            .toString() ==
                                                        val);
                                                _maxSeatsAllowed = int.tryParse(
                                                        _selectedVehicle![
                                                                'seats']
                                                            .toString()) ??
                                                    4;
                                                if (_availableSeats >
                                                    _maxSeatsAllowed)
                                                  _availableSeats =
                                                      _maxSeatsAllowed;
                                              });
                                              _persistCurrentFormState();
                                            }
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    flex: 3,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                          border: Border.all(
                                              color: Colors.grey.shade300),
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<int>(
                                          value: _availableSeats <=
                                                  _maxSeatsAllowed
                                              ? _availableSeats
                                              : _maxSeatsAllowed,
                                          isExpanded: true,
                                          icon: const Icon(
                                              Icons.keyboard_arrow_down),
                                          items: List.generate(_maxSeatsAllowed,
                                                  (index) => index + 1)
                                              .map((e) => DropdownMenuItem<int>(
                                                    value: e,
                                                    child: Row(
                                                      children: [
                                                        const Icon(
                                                            Icons
                                                                .airline_seat_recline_normal,
                                                            color:
                                                                Colors.indigo,
                                                            size: 16),
                                                        const SizedBox(
                                                            width: 6),
                                                        Text("$e Seats",
                                                            style: const TextStyle(
                                                                fontSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600)),
                                                      ],
                                                    ),
                                                  ))
                                              .toList(),
                                          onChanged: (val) {
                                            if (val != null) {
                                              setState(
                                                  () => _availableSeats = val);
                                              _persistCurrentFormState();
                                            }
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    flex: 3,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                          border: Border.all(
                                              color: Colors.grey.shade300),
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<int>(
                                          value: _allowedDelayMins.round(),
                                          isExpanded: true,
                                          icon: const Icon(
                                              Icons.keyboard_arrow_down),
                                          items: [0, 5, 10, 15, 20, 25, 30]
                                              .map((e) => DropdownMenuItem<int>(
                                                    value: e,
                                                    child: Row(
                                                      children: [
                                                        const Icon(
                                                            Icons
                                                                .access_time_rounded,
                                                            color:
                                                                Colors.orange,
                                                            size: 16),
                                                        const SizedBox(
                                                            width: 6),
                                                        Text("$e mins",
                                                            style: const TextStyle(
                                                                fontSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600)),
                                                      ],
                                                    ),
                                                  ))
                                              .toList(),
                                          onChanged: (val) {
                                            if (val != null) {
                                              setState(() => _allowedDelayMins =
                                                  val.toDouble());
                                              _persistCurrentFormState();
                                            }
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                  "Allow pickup window of +/- ${_allowedDelayMins.round()} mins",
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade700,
                                      fontWeight: FontWeight.w500)),
                              Slider(
                                value: _allowedDelayMins,
                                min: 5,
                                max: 30,
                                divisions: 5,
                                activeColor: const Color(0xFF0F4C81),
                                inactiveColor: Colors.grey.shade200,
                                onChanged: (val) {
                                  setState(() => _allowedDelayMins = val);
                                  _persistCurrentFormState();
                                },
                              ),
                            ],
                          ),

                          // 4. Ride Preferences Section
                          _buildCardWrapper(
                            children: [
                              _buildSectionHeader(
                                step: 4,
                                title: "Ride Preferences",
                                subtitle:
                                    "Set preferences for a better experience",
                                icon: Icons.star_border_rounded,
                              ),
                              const SizedBox(height: 16),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    _buildPreferenceToggle(
                                      icon: Icons.verified_user_outlined,
                                      color: Colors.green,
                                      label: "Auto Accept",
                                      value: _autoAcceptEnabled,
                                      onChanged: (val) {
                                        setState(
                                            () => _autoAcceptEnabled = val);
                                        _persistCurrentFormState();
                                      },
                                    ),
                                    _buildPreferenceToggle(
                                        icon: Icons.person_pin_circle_outlined,
                                        color: Colors.pink,
                                        label: "Women Only",
                                        value: _womenOnlyEnabled,
                                        onChanged: (val) => setState(
                                            () => _womenOnlyEnabled = val)),
                                    _buildPreferenceToggle(
                                        icon: Icons.ac_unit_outlined,
                                        color: Colors.blue,
                                        label: "AC Available",
                                        value: _acEnabled,
                                        onChanged: (val) =>
                                            setState(() => _acEnabled = val)),
                                    _buildPreferenceToggle(
                                        icon: Icons.music_note_outlined,
                                        color: Colors.purple,
                                        label: "Music Allowed",
                                        value: _musicEnabled,
                                        onChanged: (val) => setState(
                                            () => _musicEnabled = val)),
                                    _buildPreferenceToggle(
                                        icon: Icons.smoke_free_outlined,
                                        color: Colors.red,
                                        label: "No Smoking",
                                        value: _noSmokingEnabled,
                                        onChanged: (val) => setState(
                                            () => _noSmokingEnabled = val)),
                                  ],
                                ),
                              )
                            ],
                          ),

                          // 5. Ride Summary Section
                          _buildCardWrapper(
                            children: [
                              _buildSectionHeader(
                                step: 5,
                                title: "Ride Summary",
                                subtitle:
                                    "Review your ride details before publishing",
                                icon: Icons.assignment_outlined,
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: const Color(0xFFE2E8F0))),
                                child: Column(
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Column(
                                          children: [
                                            const Icon(
                                                Icons.radio_button_checked,
                                                color: Colors.green,
                                                size: 14),
                                            Container(
                                                width: 1,
                                                height: 30,
                                                color: Colors.grey),
                                            const Icon(Icons.location_on,
                                                color: Colors.red, size: 14),
                                          ],
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                  _currentRoute.pickupAddress
                                                          .isNotEmpty
                                                      ? _currentRoute
                                                          .pickupAddress
                                                      : "Not set",
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600)),
                                              const SizedBox(height: 18),
                                              Text(
                                                  _currentRoute.destAddress
                                                          .isNotEmpty
                                                      ? _currentRoute
                                                          .destAddress
                                                      : "Not set",
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600)),
                                            ],
                                          ),
                                        )
                                      ],
                                    ),
                                    const Divider(height: 24),
                                    GridView(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: 3,
                                              mainAxisSpacing: 8,
                                              crossAxisSpacing: 8,
                                              childAspectRatio: 2.5),
                                      children: [
                                        _buildSummaryItem(Icons.directions_car,
                                            "Vehicle", vehicleLabel),
                                        _buildSummaryItem(
                                            Icons.airline_seat_recline_normal,
                                            "Seats",
                                            "$_availableSeats"),
                                        _buildSummaryItem(
                                            Icons.access_time,
                                            "Departure",
                                            DateFormat('dd MMM, ')
                                                    .format(_selectedDate) +
                                                _selectedTime.format(context)),
                                        _buildSummaryItem(
                                            Icons.av_timer,
                                            "Allowed Delay",
                                            "${_allowedDelayMins.round()} mins"),
                                        _buildSummaryItem(Icons.refresh,
                                            "Repeat", "Disabled"),
                                        _buildSummaryItem(
                                            Icons.verified,
                                            "Auto Accept",
                                            _autoAcceptEnabled
                                                ? "Enabled"
                                                : "Disabled"),
                                      ],
                                    )
                                  ],
                                ),
                              )
                            ],
                          ),
                          const SizedBox(height: 12),

                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0F4C81),
                                disabledBackgroundColor: Colors.grey.shade400,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: isFormCompleteAndValid
                                  ? _handlePublishAction
                                  : null,
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.directions_car,
                                      color: Colors.white),
                                  const SizedBox(width: 12),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text("Publish Ride",
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14)),
                                      Text(
                                          "Your ride will be visible to eligible riders",
                                          style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w400)),
                                    ],
                                  ),
                                  Spacer(),
                                  Icon(Icons.arrow_forward_ios, size: 14),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
    );
  }

  Widget _buildPreferenceToggle(
      {required IconData icon,
      required Color color,
      required String label,
      required bool value,
      required ValueChanged<bool> onChanged}) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(8)),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 4),
              Text(label,
                  style: const TextStyle(
                      fontSize: 11, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          Transform.scale(
            scale: 0.7,
            child: Switch(
                value: value,
                activeColor: const Color(0xFF0F4C81),
                onChanged: onChanged),
          )
        ],
      ),
    );
  }

  Widget _buildSummaryItem(IconData icon, String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: Colors.grey),
            const SizedBox(width: 4),
            Text(title,
                style: const TextStyle(fontSize: 9, color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 2),
        Text(value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
