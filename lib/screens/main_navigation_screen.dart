import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'find_ride_screen.dart';
import 'create_ride_screen.dart';
import 'profile_screen.dart'; // <--- Yeh tumhari premium dashboard file hai
import 'scheduled_rides_screen.dart';
import 'notifications_screen.dart';

class SavedRouteData {
  LatLng? pickupCoords;
  LatLng? destCoords;
  String pickupAddress;
  String destAddress;

  SavedRouteData({
    this.pickupCoords,
    this.destCoords,
    this.pickupAddress = '',
    this.destAddress = '',
  });
}

class MainNavigationScreen extends StatefulWidget {
  final String initialPhase;
  final SavedRouteData? initialRoute;
  final bool isCoRiderInitial;
  final Function(SavedRouteData) onGlobalSwapExecuted;

  const MainNavigationScreen({
    super.key,
    required this.initialPhase,
    required this.onGlobalSwapExecuted,
    this.initialRoute,
    this.isCoRiderInitial = false,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  late SavedRouteData _currentRouteState;
  late bool _isCoRiderMode;
  List<Map<String, dynamic>> _dynamicAlerts = [];

  @override
  void initState() {
    super.initState();
    _isCoRiderMode = widget.isCoRiderInitial;
    _currentRouteState = widget.initialRoute ??
        SavedRouteData(
          pickupCoords: const LatLng(28.487715, 77.490685),
          destCoords: const LatLng(28.487715, 77.490685),
          pickupAddress: "ST Microelectronics Office, Greater Noida",
          destAddress: "ST Microelectronics Office, Greater Noida",
        );
    _loadAlertsFromDisk();
  }

  Future<void> _loadAlertsFromDisk() async {
    final prefs = await SharedPreferences.getInstance();
    final String? cachedJson = prefs.getString('st_persisted_alerts');
    if (cachedJson != null) {
      final List<dynamic> decodedList = json.decode(cachedJson);
      setState(() {
        _dynamicAlerts =
            decodedList.map((item) => Map<String, dynamic>.from(item)).toList();
      });
    } else {
      setState(() {
        _dynamicAlerts = [
          {
            "id": "init_1",
            "name": "Deepak Kumar",
            "dept": "VLSI Engine",
            "status": "PENDING"
          },
          {
            "id": "init_2",
            "name": "Shubham Tyagi",
            "dept": "Applications",
            "status": "PENDING"
          },
        ];
      });
      _saveAlertsToDisk();
    }
  }

  Future<void> _saveAlertsToDisk() async {
    final prefs = await SharedPreferences.getInstance();
    final String secureJson = json.encode(_dynamicAlerts);
    await prefs.setString('st_persisted_alerts', secureJson);
  }

  void _updateSharedRoute(SavedRouteData updated) {
    setState(() {
      _currentRouteState = updated;
    });
    widget.onGlobalSwapExecuted(updated);
  }

  void _addNewAlertRequest(Map<String, dynamic> newAlert) {
    setState(() {
      _dynamicAlerts.insert(0, newAlert);
    });
    _saveAlertsToDisk();
  }

  void _handleAlertAction(int structuralIndex, String outcomeStatus) {
    setState(() {
      _dynamicAlerts[structuralIndex]["status"] = outcomeStatus;
    });
    _saveAlertsToDisk();
  }

  List<Widget> _buildTabsList() {
    if (_isCoRiderMode) {
      return [
        FindRideScreen(
            routeData: _currentRouteState,
            onRouteChanged: _updateSharedRoute,
            onBookingTriggered: _addNewAlertRequest),
        const ScheduledRidesScreen(
          isCoRiderOnly: true,
        ),
        const NotificationsScreen(),
        const ProfileScreen(), // <--- Old Mock Hata kar direct dynamic Profile active kar di! ✅
      ];
    } else {
      return [
        FindRideScreen(
            routeData: _currentRouteState,
            onRouteChanged: _updateSharedRoute,
            onBookingTriggered: _addNewAlertRequest),
        CreateRideScreen(
            routeData: _currentRouteState, onRouteChanged: _updateSharedRoute),
        const ScheduledRidesScreen(
          isCoRiderOnly: false,
        ),
        const NotificationsScreen(),
        const ProfileScreen(), // <--- Old Mock Hata kar direct dynamic Profile active kar di! ✅
      ];
    }
  }

  List<BottomNavigationBarItem> _buildNavItems() {
    if (_isCoRiderMode) {
      return const [
        BottomNavigationBarItem(icon: Icon(Icons.search), label: "Find Ride"),
        BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month), label: "Scheduled"),
        BottomNavigationBarItem(
            icon: Icon(Icons.notifications_active), label: "Alerts"),
        BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile"), // Icon change for premium look
      ];
    } else {
      return const [
        BottomNavigationBarItem(icon: Icon(Icons.search), label: "Find Ride"),
        BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline), label: "Create Ride"),
        BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month), label: "Scheduled"),
        BottomNavigationBarItem(
            icon: Icon(Icons.notifications_active), label: "Alerts"),
        BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile"), // Icon change for premium look
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabsList = _buildTabsList();
    if (_currentIndex >= tabsList.length) _currentIndex = 0;

    return Scaffold(
      body: tabsList[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF03234B),
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _currentIndex = index),
        items: _buildNavItems(),
      ),
    );
  }
}

class AlertsNotificationTab extends StatelessWidget {
  final List<Map<String, dynamic>> alerts;
  final Function(int, String) onAction;
  const AlertsNotificationTab(
      {super.key, required this.alerts, required this.onAction});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("Enterprise Sync Alerts"),
          backgroundColor: const Color(0xFF03234B),
          foregroundColor: Colors.white),
      body: alerts.isEmpty
          ? const Center(
              child: Text("No operational notification alerts at present."))
          : ListView.builder(
              itemCount: alerts.length,
              itemBuilder: (context, index) {
                final a = alerts[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(a["name"] ?? 'Anonymous Rider',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                        "${a["dept"] ?? 'General Dev'} • Status: ${a["status"]}"),
                    trailing: a["status"] == "PENDING"
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8)),
                                onPressed: () => onAction(index, "ACCEPTED"),
                                child: const Text("Accept",
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 12)),
                              ),
                              const SizedBox(width: 4),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8)),
                                onPressed: () => onAction(index, "DECLINED"),
                                child: const Text("Decline",
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 12)),
                              ),
                            ],
                          )
                        : Text(a["status"],
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: a["status"] == "ACCEPTED"
                                    ? Colors.green
                                    : Colors.red)),
                  ),
                );
              },
            ),
    );
  }
}
