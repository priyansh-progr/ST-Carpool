import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'commute_preference_screen.dart';

class AppColors {
  static const Color primaryBlue = Color(0xFF03234B);
  static const Color stLightBlue = Color(0xFFEAF4FB);
  static const Color textDark = Color(0xFF1E293B);
  static const Color textLight = Color(0xFF64748B);
  static const Color successGreen = Color(0xFF22C55E);
  static const Color successGreenBg = Color(0xFFDCFCE7);
  static const Color warningOrange = Color(0xFFF97316);
  static const Color warningOrangeBg = Color(0xFFFFEDD5);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color cardBg = Colors.white;
  static const Color screenBg = Color(0xFFF8FAFC);
}

class RideInfo {
  final String day;
  final String date;
  final String month;
  final String from;
  final String to;
  final String time;
  final String status;
  final String detail1;
  final String detail2;
  final IconData icon1;
  final IconData icon2;
  final String trackingInfo;

  RideInfo({
    required this.day,
    required this.date,
    required this.month,
    required this.from,
    required this.to,
    required this.time,
    required this.status,
    required this.detail1,
    required this.icon1,
    required this.detail2,
    required this.icon2,
    required this.trackingInfo,
  });
}

class SmartSuggestion {
  final String title;
  final String description;
  final IconData icon;
  final bool isActionButton;
  final String buttonText;

  SmartSuggestion({
    required this.title,
    required this.description,
    required this.icon,
    this.isActionButton = false,
    this.buttonText = "",
  });
}

class ScheduledRidesScreen extends StatefulWidget {
  final bool isCoRiderOnly;

  const ScheduledRidesScreen({super.key, this.isCoRiderOnly = false});

  @override
  State<ScheduledRidesScreen> createState() => _ScheduledRidesScreenState();
}

class _ScheduledRidesScreenState extends State<ScheduledRidesScreen> {
  int _selectedView = 0;

  final String pickupAddress = "Home";
  final String destinationAddress = "ST Microelectronics";

  final Map<String, bool> officeDays = {
    'Mon': true,
    'Tue': true,
    'Wed': false,
    'Thu': true,
    'Fri': false,
  };

  List<RideInfo> drivingRidesList = [];
  List<RideInfo> travellingRidesList = [];
  List<SmartSuggestion> drivingSuggestionsList = [];
  List<SmartSuggestion> travellingSuggestionsList = [];

  @override
  void initState() {
    super.initState();
    if (widget.isCoRiderOnly) {
      _selectedView = 1;
    }
    // 5. Renamed systematically to handle loading, fetching and caching mechanisms
    loadScheduledRides();
  }

  // 5. Future-proof renamed function structure
  void loadScheduledRides() {
    drivingRidesList = [];

    drivingSuggestionsList = [
      SmartSuggestion(
        title: "You usually drive every Monday.",
        description: "Create this week's ride?",
        icon: Icons.directions_car,
        isActionButton: true,
        // 2. Updated clean action button string format
        buttonText: "Create Ride →",
      ),
    ];

    travellingRidesList = [
      RideInfo(
        day: "Mon",
        date: "02",
        month: "JUN",
        from: pickupAddress,
        to: destinationAddress,
        time: "8:45 AM",
        status: "CONFIRMED",
        detail1: "Rider: Amit Sharma",
        icon1: Icons.person_outline,
        detail2: "Seat 2 of 4",
        icon2: Icons.chair_alt,
        trackingInfo: "⏱ ETA 28 mins",
      ),
      RideInfo(
        day: "Wed",
        date: "04",
        month: "JUN",
        from: pickupAddress,
        to: destinationAddress,
        time: "8:50 AM",
        status: "PENDING",
        detail1: "Rider: Rahul Verma",
        icon1: Icons.person_outline,
        detail2: "Seat 1 of 3",
        icon2: Icons.chair_alt,
        trackingInfo: "📍 2.4 km away",
      ),
      RideInfo(
        day: "Thu",
        date: "05",
        month: "JUN",
        from: destinationAddress,
        to: pickupAddress,
        time: "6:15 PM",
        status: "CONFIRMED",
        detail1: "Rider: Neha Singh",
        icon1: Icons.person_outline,
        detail2: "Seat 1 of 4",
        icon2: Icons.chair_alt,
        trackingInfo: "⏱ ETA 15 mins",
      ),
    ];

    travellingSuggestionsList = [
      SmartSuggestion(
        title: "4 rides match your Wednesday commute.",
        description: "Based on your route and time preferences.",
        icon: Icons.alt_route,
        isActionButton: true,
        // 2. Updated clean action button string format
        buttonText: "View Matches →",
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    List<RideInfo> activeRidesList =
        (_selectedView == 0) ? drivingRidesList : travellingRidesList;

    return Scaffold(
      backgroundColor: AppColors.screenBg,
      appBar: AppBar(
        title: const Text(
          "Scheduled Rides",
          style: TextStyle(
              color: AppColors.textDark,
              fontWeight: FontWeight.bold,
              fontSize: 22),
        ),
        backgroundColor: AppColors.cardBg,
        elevation: 0,
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          if (!widget.isCoRiderOnly) ...[
            _buildSegmentedToggle(),
            const SizedBox(height: 16),
          ],
          _buildCommuteCard(),
          const SizedBox(height: 20),
          _buildSmartSuggestionsSection(),
          const SizedBox(height: 20),
          Row(
            children: [
              const Text(
                "Upcoming Scheduled Rides",
                style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 6),
              if (activeRidesList.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                      color: AppColors.primaryBlue,
                      borderRadius: BorderRadius.circular(10)),
                  child: Text("${activeRidesList.length}",
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _buildRidesMainSection(activeRidesList),
        ],
      ),
    );
  }

  Widget _buildSegmentedToggle() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: CupertinoSlidingSegmentedControl<int>(
        groupValue: _selectedView,
        backgroundColor: const Color(0xFFE2E8F0),
        thumbColor: AppColors.cardBg,
        padding: const EdgeInsets.all(4),
        children: {
          0: _buildSegmentViewLabel(Icons.directions_car_filled, "Driving",
              drivingRidesList.length, 0),
          1: _buildSegmentViewLabel(
              Icons.person_pin, "Travelling", travellingRidesList.length, 1),
        },
        onValueChanged: (int? val) {
          if (val != null) setState(() => _selectedView = val);
        },
      ),
    );
  }

  Widget _buildSegmentViewLabel(
      IconData icon, String label, int count, int index) {
    bool isSelected = _selectedView == index;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon,
              size: 18,
              color: isSelected ? AppColors.primaryBlue : AppColors.textLight),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? AppColors.textDark : AppColors.textLight,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              fontSize: 14,
            ),
          ),
          if (count > 0) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryBlue
                    : AppColors.textLight.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Text("$count",
                  style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textDark,
                      fontSize: 10,
                      fontWeight: FontWeight.bold)),
            )
          ]
        ],
      ),
    );
  }

  Widget _buildCommuteCard() {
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: AppColors.stLightBlue,
                    borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.calendar_today_outlined,
                    color: AppColors.primaryBlue, size: 20),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Your Commute",
                        style: TextStyle(
                            color: AppColors.textDark,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                    Text("Your usual office routine",
                        style: TextStyle(
                            color: AppColors.textLight, fontSize: 13)),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CommutePreferencesScreen(),
                    ),
                  );

                  if (result != null) {
                    setState(() {
                      loadScheduledRides();
                    });
                  }
                },
                icon: const Icon(Icons.edit_outlined, size: 14),
                label: const Text("Edit"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryBlue,
                  side: const BorderSide(color: AppColors.borderLight),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                ),
              )
            ],
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Row(
              children: [
                const Column(
                  children: [
                    Icon(Icons.circle, size: 8, color: AppColors.primaryBlue),
                    SizedBox(height: 4),
                    CustomPaint(
                        size: Size(1, 12), painter: DashedLinePainter()),
                    SizedBox(height: 4),
                    Icon(Icons.location_on, size: 12, color: Colors.red),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(pickupAddress,
                          style: const TextStyle(
                              color: AppColors.textDark,
                              fontSize: 13,
                              fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      Text(destinationAddress,
                          style: TextStyle(
                              color: AppColors.textDark.withOpacity(0.8),
                              fontSize: 13,
                              fontWeight: FontWeight.w500)),
                    ],
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text("Office Days",
              style: TextStyle(
                  color: AppColors.textLight.withOpacity(0.9),
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: officeDays.entries.map((entry) {
              bool isSelected = entry.value;
              return Expanded(
                child: GestureDetector(
                  onTap: () =>
                      setState(() => officeDays[entry.key] = !isSelected),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryBlue
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: isSelected
                              ? AppColors.primaryBlue
                              : AppColors.borderLight),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isSelected ? "✓ " : "○ ",
                          style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textLight,
                              fontSize: 10,
                              fontWeight: FontWeight.bold),
                        ),
                        Text(
                          entry.key,
                          style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textDark,
                              fontSize: 11,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                  child: _buildTimeBox("Morning Departure", "8:30 - 9:00 AM",
                      Icons.wb_sunny_outlined, Colors.orange)),
              const SizedBox(width: 12),
              Expanded(
                  child: _buildTimeBox("Evening Departure", "6:00 - 6:30 PM",
                      Icons.wb_twilight, Colors.deepOrangeAccent)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeBox(
      String title, String time, IconData icon, Color iconColor) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderLight)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(color: AppColors.textLight, fontSize: 11)),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(icon, color: iconColor, size: 16),
              const SizedBox(width: 6),
              Expanded(
                  child: Text(time,
                      style: const TextStyle(
                          color: AppColors.textDark,
                          fontSize: 12,
                          fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSmartSuggestionsSection() {
    List<SmartSuggestion> suggestions = (_selectedView == 0)
        ? drivingSuggestionsList
        : travellingSuggestionsList;
    if (suggestions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.auto_awesome, color: Colors.amber, size: 18),
            SizedBox(width: 6),
            Text("Smart Suggestions",
                style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 10),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: suggestions.length,
          itemBuilder: (context, index) {
            final item = suggestions[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F7FF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFD0E7FF)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(item.icon, color: AppColors.primaryBlue, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.title,
                            style: const TextStyle(
                                color: AppColors.textDark,
                                fontSize: 14,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(item.description,
                            style: const TextStyle(
                                color: AppColors.textLight, fontSize: 13)),
                        if (item.isActionButton) ...[
                          const SizedBox(height: 10),
                          // 2. Wrap button inside standard alignment box to avoid stretch
                          GestureDetector(
                            onTap: () {},
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.primaryBlue,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(item.buttonText,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold)),
                            ),
                          )
                        ]
                      ],
                    ),
                  )
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRidesMainSection(List<RideInfo> activeList) {
    bool isDrivingMode = _selectedView == 0;

    if (activeList.isEmpty) {
      String actionButtonText = isDrivingMode ? "Create Ride" : "Find Ride";
      IconData actionButtonIcon = isDrivingMode ? Icons.add : Icons.search;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderLight)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.event_busy_outlined,
                size: 48, color: AppColors.textLight),
            const SizedBox(height: 12),
            // 4. Meaningful informative empty states copy layout mapping
            const Text("No rides scheduled yet.",
                style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text(
              "Your weekly commute is saved.\nWe'll notify you when matching rides are available.",
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: AppColors.textLight, fontSize: 13, height: 1.3),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {},
              icon: Icon(actionButtonIcon, size: 18),
              label: Text(actionButtonText),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
              ),
            )
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: activeList.length,
      itemBuilder: (context, index) {
        final ride = activeList[index];
        bool isConfirmed = ride.status == "CONFIRMED";

        // 3. Dynamic setup tracking based on structural view parameters
        String ctaText = isDrivingMode ? "Manage →" : "Ride Details →";

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "${ride.day}, ${ride.date} ${ride.month}",
                    style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 14,
                        fontWeight: FontWeight.bold),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isConfirmed
                          ? AppColors.successGreenBg
                          : AppColors.warningOrangeBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.circle,
                            size: 8,
                            color: isConfirmed
                                ? AppColors.successGreen
                                : AppColors.warningOrange),
                        const SizedBox(width: 4),
                        Text(
                          isConfirmed ? "Confirmed" : "Pending",
                          style: TextStyle(
                              color: isConfirmed
                                  ? AppColors.successGreen
                                  : AppColors.warningOrange,
                              fontSize: 11,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  )
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Column(
                    children: [
                      Icon(Icons.circle_outlined,
                          size: 12, color: AppColors.textLight),
                      SizedBox(height: 4),
                      CustomPaint(
                          size: Size(1, 16), painter: DashedLinePainter()),
                      SizedBox(height: 4),
                      Icon(Icons.location_on_outlined,
                          size: 14, color: AppColors.primaryBlue),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ride.from,
                            style: const TextStyle(
                                color: AppColors.textDark,
                                fontSize: 14,
                                fontWeight: FontWeight.w500)),
                        const SizedBox(height: 14),
                        Text(ride.to,
                            style: const TextStyle(
                                color: AppColors.textDark,
                                fontSize: 14,
                                fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(ride.time,
                          style: const TextStyle(
                              color: AppColors.textDark,
                              fontSize: 15,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(
                        ride.trackingInfo,
                        style: TextStyle(
                          color: ride.trackingInfo.contains("ETA")
                              ? AppColors.primaryBlue
                              : AppColors.textLight,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: AppColors.borderLight),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(ride.icon1, size: 16, color: AppColors.textLight),
                  const SizedBox(width: 6),
                  Text(ride.detail1,
                      style: const TextStyle(
                          color: AppColors.textLight, fontSize: 13)),
                  const SizedBox(width: 18),
                  Icon(ride.icon2, size: 16, color: AppColors.textLight),
                  const SizedBox(width: 6),
                  Expanded(
                      child: Text(ride.detail2,
                          style: const TextStyle(
                              color: AppColors.textLight, fontSize: 13))),

                  // 3. Replaced basic single chevron character with dynamic premium CTA design element text mapping
                  GestureDetector(
                    onTap: () {},
                    child: Text(
                      ctaText,
                      style: const TextStyle(
                        color: AppColors.primaryBlue,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        );
      },
    );
  }
}

class DashedLinePainter extends CustomPainter {
  const DashedLinePainter();
  @override
  void paint(Canvas canvas, Size size) {
    double dashHeight = 3, dashSpace = 3, startY = 0;
    final paint = Paint()
      ..color = AppColors.textLight.withOpacity(0.5)
      ..strokeWidth = 1;
    while (startY < size.height) {
      canvas.drawLine(Offset(0, startY), Offset(0, startY + dashHeight), paint);
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
