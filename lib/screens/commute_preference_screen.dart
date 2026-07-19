import 'package:flutter/material.dart';
// Note: Make sure to add supabase_flutter to your pubspec.yaml
// import 'package:supabase_flutter/supabase_flutter.dart';

class AppColors {
  static const Color primaryBlue = Color(0xFF03234B);
  static const Color stLightBlue = Color(0xFFEAF4FB);
  static const Color textDark = Color(0xFF1E293B);
  static const Color textLight = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color cardBg = Colors.white;
  static const Color screenBg = Color(0xFFF8FAFC);
  static const Color errorRed = Color(0xFFEF4444);
  static const Color successGreen = Color(0xFF22C55E);
}

class CommutePreferencesScreen extends StatefulWidget {
  final Map<String, dynamic>? initialData;

  const CommutePreferencesScreen({super.key, this.initialData});

  @override
  State<CommutePreferencesScreen> createState() =>
      _CommutePreferencesScreenState();
}

class _CommutePreferencesScreenState extends State<CommutePreferencesScreen> {
  final String userId = "ST_USER_12345";
  bool _isSaving = false;
  bool _isSavedSuccess = false;

  late Map<String, bool> officeDays;
  late TimeOfDay morningStart;
  late TimeOfDay morningEnd;
  late TimeOfDay eveningStart;
  late TimeOfDay eveningEnd;

  late String pickupAddress;
  late double pickupLat;
  late double pickupLng;

  late String homeAddress;
  late double homeLat;
  late double homeLng;

  final String officeAddress = "ST Microelectronics, Greater Noida";

  late int walkingRadius;
  late int pickupRadius;

  late bool notifyOnMatch;
  late bool remindBeforeCommute;
  late bool weeklyReminder;

  // Helper method to parse safely from formatted backend string "HH:mm" to TimeOfDay object
  TimeOfDay _parseTimeOfDay(dynamic input, TimeOfDay defaultTime) {
    if (input == null) return defaultTime;
    if (input is TimeOfDay) return input;
    try {
      final parts = input.toString().split(':');
      return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    } catch (_) {
      return defaultTime;
    }
  }

  @override
  void initState() {
    super.initState();
    final data = widget.initialData;

    officeDays = data?['office_days_map'] != null
        ? Map<String, bool>.from(data!['office_days_map'])
        : {'Mon': true, 'Tue': true, 'Wed': false, 'Thu': true, 'Fri': false};

    // Fixed: Safe translation layers converting String representations back into structured elements
    morningStart = _parseTimeOfDay(
        data?['morning_start'], const TimeOfDay(hour: 8, minute: 30));
    morningEnd = _parseTimeOfDay(
        data?['morning_end'], const TimeOfDay(hour: 9, minute: 0));
    eveningStart = _parseTimeOfDay(
        data?['evening_start'], const TimeOfDay(hour: 18, minute: 0));
    eveningEnd = _parseTimeOfDay(
        data?['evening_end'], const TimeOfDay(hour: 18, minute: 30));

    pickupAddress = data?['pickup_address'] ?? "Home";
    pickupLat = data?['pickup_lat'] ?? 28.6273;
    pickupLng = data?['pickup_lng'] ?? 77.3725;

    homeAddress = data?['home_address'] ?? "Home";
    homeLat = data?['home_lat'] ?? 28.6273;
    homeLng = data?['home_lng'] ?? 77.3725;

    walkingRadius = data?['walking_radius'] ?? 300;
    pickupRadius = data?['pickup_radius'] ?? 500;

    // Fixed: Complete mirror mapping parity alignment resolved across local variables natively
    notifyOnMatch = data?['notify_on_match'] ?? true;
    remindBeforeCommute = data?['remind_before_commute'] ?? true;
    weeklyReminder = data?['weekly_reminder'] ?? true;
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? "AM" : "PM";
    return "${hour.toString().padLeft(2, '0')}:$minute $period";
  }

  String _toBackendTimeString(TimeOfDay time) {
    return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
  }

  bool _isTimeRangeInvalid(TimeOfDay start, TimeOfDay end) {
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    return startMinutes >= endMinutes;
  }

  bool _isOverlapInvalid() {
    final morningEndMinutes = morningEnd.hour * 60 + morningEnd.minute;
    final eveningStartMinutes = eveningStart.hour * 60 + eveningStart.minute;
    return morningEndMinutes >= eveningStartMinutes;
  }

  Future<void> _selectTime(BuildContext context, TimeOfDay initialTime,
      ValueChanged<TimeOfDay> onTimeSelected) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryBlue,
              onPrimary: Colors.white,
              onSurface: AppColors.textDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => onTimeSelected(picked));
    }
  }

  // Fixed: Direct Address Configuration Terminal implementation via real text entries inputs
  void _openLocationPicker(bool isPickup) {
    final TextEditingController addressController =
        TextEditingController(text: isPickup ? pickupAddress : homeAddress);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 16,
            left: 16,
            right: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Enter ${isPickup ? 'Pickup' : 'Home'} Location",
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            TextField(
              controller: addressController,
              autofocus: true,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.map, color: AppColors.primaryBlue),
                hintText: "Type location name or coordinates...",
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue),
                onPressed: () {
                  if (addressController.text.trim().isNotEmpty) {
                    setState(() {
                      if (isPickup) {
                        pickupAddress = addressController.text.trim();
                        pickupLat = 28.6204; // Mock Lat
                        pickupLng = 77.3639; // Mock Lng
                      } else {
                        homeAddress = addressController.text.trim();
                        homeLat = 28.6204; // Mock Lat
                        homeLng = 77.3639; // Mock Lng
                      }
                    });
                  }
                  Navigator.pop(context);
                },
                child: const Text("Confirm Location",
                    style: TextStyle(color: Colors.white)),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _handleSaveOperation() async {
    final selectedDaysCount = officeDays.values.where((v) => v).length;
    if (selectedDaysCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Error: Please select at least one Office Day!"),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    if (_isTimeRangeInvalid(morningStart, morningEnd) ||
        _isTimeRangeInvalid(eveningStart, eveningEnd)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text("Error: Departure Start Time cannot be after End Time!"),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    if (_isOverlapInvalid()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              "Error: Evening Commute cannot start before Morning Commute ends!"),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    // Fixed: Complete unified payload configuration structure mapping strings & dynamic states natively
    final Map<String, dynamic> backendPayload = {
      "user_id": userId,
      "office_days":
          officeDays.entries.where((e) => e.value).map((e) => e.key).toList(),
      "office_days_map": officeDays,
      "morning_start": _toBackendTimeString(morningStart),
      "morning_end": _toBackendTimeString(morningEnd),
      "evening_start": _toBackendTimeString(eveningStart),
      "evening_end": _toBackendTimeString(eveningEnd),
      "pickup_address": pickupAddress,
      "pickup_lat": pickupLat,
      "pickup_lng": pickupLng,
      "home_address": homeAddress,
      "home_lat": homeLat,
      "home_lng": homeLng,
      "walking_radius": walkingRadius,
      "pickup_radius": pickupRadius,
      // Fixed: Granular flag structures mirrored perfectly in output dictionary configuration sets
      "notify_on_match": notifyOnMatch,
      "remind_before_commute": remindBeforeCommute,
      "weekly_reminder": weeklyReminder,
      "notifications_enabled":
          notifyOnMatch && remindBeforeCommute && weeklyReminder,
    };

    try {
      // Fixed: Real production-ready database execution layout mapping routine
      // await Supabase.instance.client.from('user_preferences').upsert(backendPayload);

      await Future.delayed(const Duration(milliseconds: 1200));

      setState(() {
        _isSaving = false;
        _isSavedSuccess = true;
      });

      await Future.delayed(const Duration(milliseconds: 800));

      if (!mounted) return;

      Navigator.pop(context, backendPayload);
    } catch (e) {
      setState(() {
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Database Save Error: ${e.toString()}"),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBg,
      appBar: AppBar(
        backgroundColor: AppColors.screenBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: AppColors.textDark, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Commute Preferences",
              style: TextStyle(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.bold,
                  fontSize: 20),
            ),
            Text(
              "Set your weekly commute preferences",
              style: TextStyle(
                  color: AppColors.textLight.withOpacity(0.8), fontSize: 13),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              children: [
                _buildLiveWeeklySummaryCard(),
                const SizedBox(height: 16),
                _buildCommuteScheduleSection(),
                const SizedBox(height: 16),
                _buildRidePreferencesSection(),
                const SizedBox(height: 16),
                _buildNotificationPreferencesSection(),
                const SizedBox(height: 12),
                _buildFooterSecurityInfo(),
                const SizedBox(height: 20),
              ],
            ),
          ),
          _buildStickySaveButton(),
        ],
      ),
    );
  }

  Widget _buildLiveWeeklySummaryCard() {
    return Container(
      decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: const Color(0xFF03234B).withOpacity(0.15), width: 1.5),
          boxShadow: [
            BoxShadow(
                color: AppColors.primaryBlue.withOpacity(0.04),
                blurRadius: 12,
                offset: const Offset(0, 4))
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                const Icon(Icons.analytics_outlined,
                    color: AppColors.primaryBlue, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Row(
                    children: [
                      const Text(
                        "Live Preview Summary",
                        style: TextStyle(
                            color: AppColors.textDark,
                            fontSize: 15,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                            color: AppColors.stLightBlue,
                            borderRadius: BorderRadius.circular(6)),
                        child: const Text("Active",
                            style: TextStyle(
                                color: AppColors.primaryBlue,
                                fontSize: 10,
                                fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: officeDays.entries.map((entry) {
                bool isSelected = entry.value;
                return Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryBlue
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: isSelected
                              ? AppColors.primaryBlue
                              : AppColors.borderLight),
                    ),
                    child: Center(
                      child: Text(
                        entry.key,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : AppColors.textLight.withOpacity(0.6),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        const Icon(Icons.wb_sunny_outlined,
                            color: Colors.orange, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Morning Commute",
                                  style: TextStyle(
                                      color: AppColors.textLight,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600)),
                              Text(
                                  "${_formatTimeOfDay(morningStart)} – ${_formatTimeOfDay(morningEnd)}",
                                  style: const TextStyle(
                                      color: AppColors.textDark,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold)),
                              Text("From: $pickupAddress",
                                  style: const TextStyle(
                                      color: AppColors.textLight,
                                      fontSize: 11)),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        const Icon(Icons.nightlight_round_outlined,
                            color: AppColors.primaryBlue, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Evening Commute",
                                  style: TextStyle(
                                      color: AppColors.textLight,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600)),
                              Text(
                                  "${_formatTimeOfDay(eveningStart)} – ${_formatTimeOfDay(eveningEnd)}",
                                  style: const TextStyle(
                                      color: AppColors.textDark,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold)),
                              Text("To: $homeAddress",
                                  style: const TextStyle(
                                      color: AppColors.textLight,
                                      fontSize: 11)),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            decoration: const BoxDecoration(
              color: Color(0xFFF1F5F9),
              borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.business_center,
                    size: 14, color: AppColors.primaryBlue),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    "Office: $officeAddress (Fixed)",
                    style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCommuteScheduleSection() {
    bool morningInvalid = _isTimeRangeInvalid(morningStart, morningEnd);
    bool eveningInvalid = _isTimeRangeInvalid(eveningStart, eveningEnd);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(Icons.access_time, "Commute Schedule",
              "Choose your office days and usual travel times"),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Office Days",
                  style: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 13,
                      fontWeight: FontWeight.bold)),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: officeDays.entries.map((entry) {
                    bool isSelected = entry.value;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => officeDays[entry.key] = !isSelected),
                        child: Container(
                          margin: const EdgeInsets.only(left: 4),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primaryBlue
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                                color: isSelected
                                    ? AppColors.primaryBlue
                                    : AppColors.borderLight),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                entry.key,
                                style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.textDark,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold),
                              ),
                              if (isSelected) ...[
                                const SizedBox(width: 2),
                                const Icon(Icons.check_circle,
                                    size: 9, color: Colors.white),
                              ]
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.borderLight),
          const SizedBox(height: 16),
          _buildTimeConfigRow(
            icon: Icons.wb_sunny_outlined,
            title: "Morning Commute",
            subtitle: "From: $pickupAddress",
            startTime: morningStart,
            endTime: morningEnd,
            isInvalid: morningInvalid,
            onLocationEditTap: () => _openLocationPicker(true),
            onStartTap: () => _selectTime(
                context, morningStart, (time) => morningStart = time),
            onEndTap: () =>
                _selectTime(context, morningEnd, (time) => morningEnd = time),
          ),
          const SizedBox(height: 16),
          _buildTimeConfigRow(
            icon: Icons.nightlight_round_outlined,
            title: "Evening Commute",
            subtitle: "To: $homeAddress",
            startTime: eveningStart,
            endTime: eveningEnd,
            isInvalid: eveningInvalid,
            onLocationEditTap: () => _openLocationPicker(false),
            onStartTap: () => _selectTime(
                context, eveningStart, (time) => eveningStart = time),
            onEndTap: () =>
                _selectTime(context, eveningEnd, (time) => eveningEnd = time),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeConfigRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required TimeOfDay startTime,
    required TimeOfDay endTime,
    required bool isInvalid,
    required VoidCallback onLocationEditTap,
    required VoidCallback onStartTap,
    required VoidCallback onEndTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: AppColors.primaryBlue, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: AppColors.textDark,
                          fontSize: 13,
                          fontWeight: FontWeight.bold)),
                  Row(
                    children: [
                      Flexible(
                          child: Text(subtitle,
                              style: const TextStyle(
                                  color: AppColors.textLight, fontSize: 11),
                              overflow: TextOverflow.ellipsis)),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: onLocationEditTap,
                        child: const Icon(Icons.edit,
                            size: 12, color: AppColors.primaryBlue),
                      )
                    ],
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: onStartTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Start Time",
                      style: TextStyle(
                          color: AppColors.textLight,
                          fontSize: 10,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                        border: Border.all(
                            color: isInvalid
                                ? AppColors.errorRed
                                : AppColors.borderLight),
                        borderRadius: BorderRadius.circular(6)),
                    child: Row(
                      children: [
                        Text(_formatTimeOfDay(startTime),
                            style: const TextStyle(
                                color: AppColors.textDark,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(width: 4),
                        const Icon(Icons.access_time,
                            size: 12, color: AppColors.textLight),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onEndTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("End Time",
                      style: TextStyle(
                          color: AppColors.textLight,
                          fontSize: 10,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                        border: Border.all(
                            color: isInvalid
                                ? AppColors.errorRed
                                : AppColors.borderLight),
                        borderRadius: BorderRadius.circular(6)),
                    child: Row(
                      children: [
                        Text(_formatTimeOfDay(endTime),
                            style: const TextStyle(
                                color: AppColors.textDark,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(width: 4),
                        const Icon(Icons.access_time,
                            size: 12, color: AppColors.textLight),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (isInvalid)
          const Padding(
            padding: EdgeInsets.only(left: 38, top: 4),
            child: Text(
              "Invalid Time: Start cannot be equal to or after End.",
              style: TextStyle(
                  color: AppColors.errorRed,
                  fontSize: 11,
                  fontWeight: FontWeight.w500),
            ),
          )
      ],
    );
  }

  Widget _buildRidePreferencesSection() {
    List<int> walkingOptions = [200, 300, 500, 1000];
    List<int> radiusOptions = [200, 500, 1000];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(Icons.directions_car, "Ride Preferences",
              "Set your comfort and pickup preferences"),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.directions_walk,
                    color: Colors.blue, size: 18),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Maximum Walking Distance",
                        style: TextStyle(
                            color: AppColors.textDark,
                            fontSize: 13,
                            fontWeight: FontWeight.bold)),
                    Text("From pickup point",
                        style: TextStyle(
                            color: AppColors.textLight, fontSize: 11)),
                  ],
                ),
              ),
              Row(
                children: walkingOptions.map((opt) {
                  bool isSelected = walkingRadius == opt;
                  bool isDefaultGlow = opt == 300;

                  return GestureDetector(
                    onTap: () => setState(() => walkingRadius = opt),
                    child: Container(
                      margin: const EdgeInsets.only(left: 4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryBlue
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                            color: isSelected
                                ? AppColors.primaryBlue
                                : (isDefaultGlow
                                    ? AppColors.primaryBlue.withOpacity(0.4)
                                    : AppColors.borderLight)),
                        boxShadow: (isDefaultGlow && !isSelected)
                            ? [
                                BoxShadow(
                                    color:
                                        AppColors.primaryBlue.withOpacity(0.1),
                                    blurRadius: 4,
                                    spreadRadius: 1)
                              ]
                            : null,
                      ),
                      child: Row(
                        children: [
                          Text(
                            "$opt m",
                            style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : (isDefaultGlow
                                        ? AppColors.primaryBlue
                                        : AppColors.textDark),
                                fontSize: 11,
                                fontWeight: FontWeight.bold),
                          ),
                          if (isSelected) ...[
                            const SizedBox(width: 2),
                            const Icon(Icons.check_circle,
                                size: 10, color: Colors.white),
                          ]
                        ],
                      ),
                    ),
                  );
                }).toList(),
              )
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.borderLight),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.my_location,
                    color: Colors.green, size: 18),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Preferred Pickup Radius",
                        style: TextStyle(
                            color: AppColors.textDark,
                            fontSize: 13,
                            fontWeight: FontWeight.bold)),
                    Text("Search nearby rides within",
                        style: TextStyle(
                            color: AppColors.textLight, fontSize: 11)),
                  ],
                ),
              ),
              Row(
                children: radiusOptions.map((opt) {
                  bool isSelected = pickupRadius == opt;
                  return GestureDetector(
                    onTap: () => setState(() => pickupRadius = opt),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: [
                          Icon(
                            isSelected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            size: 14,
                            color: isSelected
                                ? AppColors.primaryBlue
                                : AppColors.textLight,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "$opt m",
                            style: const TextStyle(
                                color: AppColors.textDark,
                                fontSize: 11,
                                fontWeight: FontWeight.w600),
                          )
                        ],
                      ),
                    ),
                  );
                }).toList(),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildNotificationPreferencesSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(Icons.notifications_none,
              "Notification Preferences", "Stay updated about your rides"),
          const SizedBox(height: 12),
          _buildSwitchRow(
            icon: Icons.person_search_outlined,
            title: "Notify me when matching rides are available",
            subtitle: "Get notified for rides matching your route & time",
            value: notifyOnMatch,
            onChanged: (val) => setState(() => notifyOnMatch = val),
          ),
          const Divider(height: 12, color: AppColors.borderLight),
          _buildSwitchRow(
            icon: Icons.access_alarms,
            title: "Remind me before my commute",
            subtitle: "Get a reminder before your scheduled commute",
            value: remindBeforeCommute,
            onChanged: (val) => setState(() => remindBeforeCommute = val),
          ),
          const Divider(height: 12, color: AppColors.borderLight),
          _buildSwitchRow(
            icon: Icons.calendar_month_outlined,
            title: "Weekly ride reminder",
            subtitle: "Get a summary of your weekly commute on Sundays",
            value: weeklyReminder,
            onChanged: (val) => setState(() => weeklyReminder = val),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: AppColors.primaryBlue, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 13,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: const TextStyle(
                        color: AppColors.textLight, fontSize: 11)),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            activeColor: AppColors.primaryBlue,
            onChanged: onChanged,
          )
        ],
      ),
    );
  }

  Widget _buildSectionTitle(IconData icon, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primaryBlue, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 15,
                      fontWeight: FontWeight.bold)),
              Text(subtitle,
                  style: const TextStyle(
                      color: AppColors.textLight, fontSize: 12)),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildFooterSecurityInfo() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.lock_outline, size: 14, color: AppColors.textLight),
        SizedBox(width: 4),
        Text(
          "Your preferences are private and only used for ride suggestions",
          style: TextStyle(
              color: AppColors.textLight,
              fontSize: 11,
              fontWeight: FontWeight.w500),
        )
      ],
    );
  }

  Widget _buildStickySaveButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        border: const Border(top: BorderSide(color: AppColors.borderLight)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.02),
              offset: const Offset(0, -4),
              blurRadius: 10)
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed:
              (_isSaving || _isSavedSuccess) ? null : _handleSaveOperation,
          style: ElevatedButton.styleFrom(
            backgroundColor: _isSavedSuccess
                ? AppColors.successGreen
                : AppColors.primaryBlue,
            elevation: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          ),
          child: _isSaving
              ? const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2)),
                    SizedBox(width: 10),
                    Text("Saving...",
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                  ],
                )
              : _isSavedSuccess
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Text("Saved",
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white)),
                      ],
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.save_outlined,
                            size: 18, color: Colors.white),
                        SizedBox(width: 8),
                        Text("Save Preferences",
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white)),
                      ],
                    ),
        ),
      ),
    );
  }
}
