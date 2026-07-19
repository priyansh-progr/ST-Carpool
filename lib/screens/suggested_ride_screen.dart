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
}

class SuggestedRideScreen extends StatefulWidget {
  const SuggestedRideScreen({super.key});

  @override
  State<SuggestedRideScreen> createState() => _SuggestedRideScreenState();
}

class _SuggestedRideScreenState extends State<SuggestedRideScreen> {
  bool _isLoading = true;
  bool _isPublishing = false;

  String day = "Monday";
  String time = "08:45 AM";
  String pickup = "Home, Sector 62, Noida";
  String destination = "ST Microelectronics, Greater Noida";
  String vehicle = "Tata Nexon Ev (Electric)";
  int seats = 3;
  int allowedDelay = 5;
  bool autoAccept = false;
  bool recurringRide = true;
  int expectedMatches = 4;
  double carbonSavings = 2.4;

  @override
  void initState() {
    super.initState();
    _loadSuggestion();
  }

  Future<void> _loadSuggestion() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 600));
    _populateRide();
  }

  void _populateRide() {
    setState(() {
      day = "Monday";
      time = "08:45 AM";
      pickup = "Home, Sector 62, Noida";
      destination = "ST Microelectronics, Greater Noida";
      _isLoading = false;
    });
  }

  void _editPickup() {
    // TODO: Connect Place Autocomplete Engine
  }

  void _editDestination() {}

  void _changeSeats(int value) {
    if (value >= 1 && value <= 6) {
      setState(() => seats = value);
    }
  }

  void _changeAllowedDelay(int value) {
    if (value >= 0 && value <= 15) {
      setState(() => allowedDelay = value);
    }
  }

  void _toggleAutoAccept(bool value) {
    setState(() => autoAccept = value);
  }

  void _toggleRecurring(bool value) {
    setState(() => recurringRide = value);
  }

  Future<void> _publishRide() async {
    setState(() => _isPublishing = true);
    await Future.delayed(const Duration(milliseconds: 1000));
    setState(() => _isPublishing = false);
    _showPublishSuccess();
  }

  void _showPublishSuccess() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle,
                color: AppColors.successGreen, size: 56),
            const SizedBox(height: 16),
            const Text("Ride Published Successfully!",
                style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
                "We've notified recurring co-riders on your route schedule.",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textLight, fontSize: 13)),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24)),
                    elevation: 0),
                child: const Text("Awesome",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }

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
        title: const Text("Suggested Ride",
            style: TextStyle(
                color: AppColors.textDark,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildHeroCard(),
                const SizedBox(height: 14),
                _buildRouteCard(),
                const SizedBox(height: 14),
                _buildTimeCard(),
                const SizedBox(height: 14),
                _buildVehicleCard(),
                const SizedBox(height: 14),
                _buildRideOptionsCard(),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: _buildExpectedMatchesCard()),
                    const SizedBox(width: 12),
                    Expanded(child: _buildCarbonSavingsCard()),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
          _buildPublishButton(),
        ],
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [AppColors.primaryBlue, Color(0xFF0A3A75)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, color: Colors.amber, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Suggested for your Monday commute",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                    "Prefilled based on your standard Monday routine preference mappings.",
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 12,
                        height: 1.3)),
              ],
            ),
          )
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
          const Text("Trip Route",
              style: TextStyle(
                  color: AppColors.textLight,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              const Column(
                children: [
                  Icon(Icons.circle_outlined,
                      size: 12, color: AppColors.textLight),
                  SizedBox(height: 4),
                  Icon(Icons.more_vert, size: 12, color: AppColors.borderLight),
                  SizedBox(height: 4),
                  Icon(Icons.location_on,
                      size: 14, color: AppColors.primaryBlue),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: _editPickup,
                      child: Row(
                        children: [
                          Expanded(
                              child: Text(pickup,
                                  style: const TextStyle(
                                      color: AppColors.textDark,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500),
                                  overflow: TextOverflow.ellipsis)),
                          const Icon(Icons.edit,
                              size: 12, color: AppColors.primaryBlue),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                            child: Text(destination,
                                style: const TextStyle(
                                    color: AppColors.textDark,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis)),
                        Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                                color: AppColors.screenBg,
                                borderRadius: BorderRadius.circular(4)),
                            child: const Text("Fixed",
                                style: TextStyle(
                                    color: AppColors.textLight,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold)))
                      ],
                    ),
                  ],
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildTimeCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderLight)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_month,
                  color: AppColors.primaryBlue, size: 20),
              const SizedBox(width: 8),
              Text(day,
                  style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 14,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
                color: AppColors.stLightBlue,
                borderRadius: BorderRadius.circular(8)),
            child: Text(time,
                style: const TextStyle(
                    color: AppColors.primaryBlue,
                    fontSize: 13,
                    fontWeight: FontWeight.bold)),
          )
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
          const Icon(Icons.directions_car,
              color: AppColors.textLight, size: 20),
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
                Text(vehicle,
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

  Widget _buildRideOptionsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderLight)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Offered Seats",
                  style: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 13,
                      fontWeight: FontWeight.bold)),
              Row(
                children: [
                  IconButton(
                      icon: const Icon(Icons.remove_circle_outline, size: 20),
                      onPressed: () => _changeSeats(seats - 1)),
                  Text("$seats",
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.bold)),
                  IconButton(
                      icon: const Icon(Icons.add_circle_outline, size: 20),
                      onPressed: () => _changeSeats(seats + 1)),
                ],
              )
            ],
          ),
          const Divider(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Allowed Delay Window",
                  style: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 13,
                      fontWeight: FontWeight.bold)),
              Row(
                children: [
                  IconButton(
                      icon: const Icon(Icons.remove, size: 16),
                      onPressed: () => _changeAllowedDelay(allowedDelay - 5)),
                  Text("± $allowedDelay mins",
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600)),
                  IconButton(
                      icon: const Icon(Icons.add, size: 16),
                      onPressed: () => _changeAllowedDelay(allowedDelay + 5)),
                ],
              )
            ],
          ),
          const Divider(height: 12),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text("Auto-Accept Bookings",
                style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 13,
                    fontWeight: FontWeight.bold)),
            value: autoAccept,
            activeColor: AppColors.primaryBlue,
            onChanged: _toggleAutoAccept,
          ),
          const Divider(height: 12),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text("Publish as Recurring Routine",
                style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 13,
                    fontWeight: FontWeight.bold)),
            value: recurringRide,
            activeColor: AppColors.primaryBlue,
            onChanged: _toggleRecurring,
          ),
        ],
      ),
    );
  }

  Widget _buildExpectedMatchesCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderLight)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.people_outline,
              color: AppColors.primaryBlue, size: 20),
          const SizedBox(height: 8),
          Text("$expectedMatches Co-Riders",
              style: const TextStyle(
                  color: AppColors.textDark,
                  fontSize: 13,
                  fontWeight: FontWeight.bold)),
          const Text("Active on this corridor path match window.",
              style: TextStyle(color: AppColors.textLight, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildCarbonSavingsCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderLight)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.eco_outlined, color: Colors.green, size: 20),
          const SizedBox(height: 8),
          Text("$carbonSavings KG Saved",
              style: const TextStyle(
                  color: AppColors.textDark,
                  fontSize: 13,
                  fontWeight: FontWeight.bold)),
          const Text("Estimated CO₂ saved",
              style: TextStyle(color: AppColors.textLight, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildPublishButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
          color: AppColors.cardBg,
          border: Border(top: BorderSide(color: AppColors.borderLight))),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: _isPublishing ? null : _publishRide,
          style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              elevation: 0),
          child: _isPublishing
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2))
              : const Text("Publish Ride",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}
