import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryBlue = Color(0xFF03234B);
  static const Color stLightBlue = Color(0xFFEAF4FB);
  static const Color textDark = Color(0xFF1E293B);
  static const Color textLight = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color cardBg = Colors.white;
  static const Color screenBg = Color(0xFFF8FAFC);
  static const Color successGreen = Color(0xFF22C55E);
  static const Color successGreenBg = Color(0xFFDCFCE7);
  static const Color errorRed = Color(0xFFEF4444);
}

class RideDetailsScreen extends StatefulWidget {
  final String rideId;
  const RideDetailsScreen({super.key, required this.rideId});

  @override
  State<RideDetailsScreen> createState() => _RideDetailsScreenState();
}

class _RideDetailsScreenState extends State<RideDetailsScreen> {
  bool _isLoading = true;

  String status = "CONFIRMED";
  String driverName = "Amit Sharma";
  String driverRating = "4.9";
  String fromAddress = "Home, Sector 62, Noida";
  String toAddress = "ST Microelectronics, Greater Noida";
  String vehicleInfo = "Tata Nexon Ev - UP16 AB 1234";
  String travelTime = "8:45 AM";
  List<String> passengers = [
    "You (Seat 2)",
    "Rahul Verma (Seat 1)",
    "Neha Singh (Seat 3)"
  ];

  @override
  void initState() {
    super.initState();
    _loadRideDetails();
  }

  Future<void> _loadRideDetails() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() => _isLoading = false);
  }

  Future<void> _cancelRide() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Cancel Ride?"),
        content: const Text(
            "Are you sure you want to drop out from this scheduled pipeline corridor slot assignment?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text("No")),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text("Ride slot cancelled successfully"),
                  backgroundColor: AppColors.errorRed));
              Navigator.pop(context);
            },
            child: const Text("Yes, Cancel",
                style: TextStyle(color: AppColors.errorRed)),
          ),
        ],
      ),
    );
  }

  Future<void> _contactRider() async {}

  Future<void> _shareRide() async {}

  void _navigateToMap() {}

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
          body: Center(
              child: CircularProgressIndicator(color: AppColors.primaryBlue)));
    }

    return Scaffold(
      backgroundColor: AppColors.screenBg,
      appBar: AppBar(
        backgroundColor: AppColors.cardBg,
        elevation: 0,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new,
                size: 18, color: AppColors.textDark),
            onPressed: () => Navigator.pop(context)),
        title: const Text("Ride Allocation Details",
            style: TextStyle(
                color: AppColors.textDark,
                fontWeight: FontWeight.bold,
                fontSize: 17)),
        actions: [
          IconButton(
              icon: const Icon(Icons.share_outlined,
                  color: AppColors.textDark, size: 20),
              onPressed: _shareRide),
          IconButton(
              icon: const Icon(Icons.map_outlined,
                  color: AppColors.primaryBlue, size: 20),
              onPressed: _navigateToMap),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildRideStatus(),
          const SizedBox(height: 14),
          _buildDriverCard(),
          const SizedBox(height: 14),
          _buildRouteCard(),
          const SizedBox(height: 14),
          _buildPassengersCard(),
          const SizedBox(height: 14),
          _buildVehicleCard(),
          const SizedBox(height: 14),
          _buildTimelineCard(),
          const SizedBox(height: 24),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildRideStatus() {
    bool isConfirmed = status == "CONFIRMED";
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isConfirmed ? AppColors.successGreenBg : AppColors.stLightBlue,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("Allocation Status",
              style: TextStyle(
                  color: isConfirmed
                      ? AppColors.successGreen
                      : AppColors.primaryBlue,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
          Text(status,
              style: TextStyle(
                  color: isConfirmed
                      ? AppColors.successGreen
                      : AppColors.primaryBlue,
                  fontSize: 14,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildDriverCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderLight)),
      child: Row(
        children: [
          CircleAvatar(
              backgroundColor: AppColors.stLightBlue,
              child: Text(driverName[0],
                  style: const TextStyle(
                      color: AppColors.primaryBlue,
                      fontWeight: FontWeight.bold))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(driverName,
                    style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 14,
                        fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 14),
                    const SizedBox(width: 4),
                    Text(driverRating,
                        style: const TextStyle(
                            color: AppColors.textLight, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
              icon: const Icon(Icons.phone_in_talk_outlined,
                  color: AppColors.primaryBlue),
              onPressed: _contactRider)
        ],
      ),
    );
  }

  Widget _buildRouteCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderLight)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Route",
                  style: TextStyle(
                      color: AppColors.textLight,
                      fontSize: 11,
                      fontWeight: FontWeight.bold)),
              Text(travelTime,
                  style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 13,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Column(
                children: [
                  Icon(Icons.radio_button_checked,
                      size: 14, color: AppColors.textLight),
                  SizedBox(height: 24),
                  Icon(Icons.location_on,
                      size: 14, color: AppColors.primaryBlue),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fromAddress,
                        style: const TextStyle(
                            color: AppColors.textDark,
                            fontSize: 13,
                            fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 24),
                    Text(toAddress,
                        style: const TextStyle(
                            color: AppColors.textDark,
                            fontSize: 13,
                            fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildPassengersCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderLight)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Passengers",
              style: TextStyle(
                  color: AppColors.textLight,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...passengers.map((passenger) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  children: [
                    const Icon(Icons.airline_seat_recline_normal,
                        size: 16, color: AppColors.primaryBlue),
                    const SizedBox(width: 8),
                    Text(passenger,
                        style: const TextStyle(
                            color: AppColors.textDark, fontSize: 13)),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildVehicleCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderLight)),
      child: Row(
        children: [
          const Icon(Icons.time_to_leave, color: AppColors.textLight, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Vehicle",
                    style: TextStyle(
                        color: AppColors.textLight,
                        fontSize: 11,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(vehicleInfo,
                    style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 13,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTimelineCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderLight)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Ride Timeline",
              style: TextStyle(
                  color: AppColors.textLight,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildTimelineRow("08:15 AM",
              "Driver departed from sequence origin location baseline path."),
          _buildTimelineRow("08:35 AM",
              "Approaching matching zone parameters buffer radius layout."),
        ],
      ),
    );
  }

  Widget _buildTimelineRow(String timestamp, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(timestamp,
              style: const TextStyle(
                  color: AppColors.primaryBlue,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
          const SizedBox(width: 12),
          Expanded(
              child: Text(label,
                  style: const TextStyle(
                      color: AppColors.textDark, fontSize: 12))),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        onPressed: _cancelRide,
        icon: const Icon(Icons.cancel_outlined, size: 18),
        label: const Text("Cancel Ride",
            style: TextStyle(fontWeight: FontWeight.bold)),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.errorRed,
          side: const BorderSide(color: AppColors.errorRed),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        ),
      ),
    );
  }
}
