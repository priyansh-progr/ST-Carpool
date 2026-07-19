import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _selectedPeriod = "WEEK";

  final List<Map<String, dynamic>> _journeyStages = [
    {"name": "Seedling", "icon": "🌱", "isCurrent": true, "isUnlocked": true},
    {
      "name": "Green Rider",
      "icon": "🚴",
      "isCurrent": false,
      "isUnlocked": false
    },
    {
      "name": "Eco Warrior",
      "icon": "⚔",
      "isCurrent": false,
      "isUnlocked": false
    },
    {
      "name": "Carbon Champ",
      "icon": "🏆",
      "isCurrent": false,
      "isUnlocked": false
    },
    {
      "name": "Protector",
      "icon": "🌍",
      "isCurrent": false,
      "isUnlocked": false
    },
  ];

  final List<Map<String, dynamic>> _availableRewards = [
    {
      "title": "Coffee Coupon",
      "desc": "Starbucks Brew",
      "icon": "☕",
      "color": const Color(0xFFE0F2F1),
      "textColor": const Color(0xFF004D40)
    },
    {
      "title": "Lunch Coupon",
      "desc": "Corporate Cafeteria",
      "icon": "🍔",
      "color": const Color(0xFFFFF3E0),
      "textColor": const Color(0xFFE65100)
    },
    {
      "title": "Recognition",
      "desc": "Digital Award Certificate",
      "icon": "🏅",
      "color": const Color(0xFFE8EAF6),
      "textColor": const Color(0xFF1A237E)
    },
    {
      "title": "Extra Leave",
      "desc": "+2 Hours Earned",
      "icon": "🕒",
      "color": const Color(0xFFE8F5E9),
      "textColor": const Color(0xFF1B5E20)
    },
  ];

  final Map<String, Map<String, dynamic>> _periodData = {
    "DAY": {
      "fuel": "5.2 L",
      "fuelSub": "↗ +2%",
      "fuelIsGood": true,
      "money": "₹420",
      "moneySub": "↗ +5%",
      "moneyIsGood": true,
      "co2": "9 kg",
      "co2Sub": "↗ +3%",
      "co2IsGood": true,
      "credits": "120",
      "creditsSub": "↗ +8%",
      "creditsIsGood": true,
      "streak": "14",
      "trees": "0.4 Trees Saved",
      "km": "12 km Avoided",
    },
    "WEEK": {
      "fuel": "42.6 L",
      "fuelSub": "↗ +12%",
      "fuelIsGood": true,
      "money": "₹4,820",
      "moneySub": "↗ +18%",
      "moneyIsGood": true,
      "co2": "88 kg",
      "co2Sub": "↗ +15%",
      "co2IsGood": true,
      "credits": "1,240",
      "creditsSub": "↗ +22%",
      "creditsIsGood": true,
      "streak": "14",
      "trees": "4.2 Trees Saved",
      "km": "1,250 km Avoided",
    },
    "MONTH": {
      "fuel": "182.0 L",
      "fuelSub": "↗ +8%",
      "fuelIsGood": true,
      "money": "₹19,340",
      "moneySub": "↗ +11%",
      "moneyIsGood": true,
      "co2": "340 kg",
      "co2Sub": "↗ +9%",
      "co2IsGood": true,
      "credits": "5,100",
      "creditsSub": "↗ +14%",
      "creditsIsGood": true,
      "streak": "14",
      "trees": "16.8 Trees Saved",
      "km": "5,400 km Avoided",
    },
    "YEAR": {
      "fuel": "1,940.5 L",
      "fuelSub": "↗ +14%",
      "fuelIsGood": true,
      "money": "₹2,14,500",
      "moneySub": "↗ +16%",
      "moneyIsGood": true,
      "co2": "3,820 kg",
      "co2Sub": "↘ -2%",
      "co2IsGood": false,
      "credits": "54,200",
      "creditsSub": "↗ +22%",
      "creditsIsGood": true,
      "streak": "14",
      "trees": "184.2 Trees Saved",
      "km": "62,000 km Avoided",
    }
  };

  @override
  Widget build(BuildContext context) {
    final currentMetrics = _periodData[_selectedPeriod]!;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FA),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 48, 20, 32),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF03234B), Color(0xFF0A366F)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(36),
                  bottomRight: Radius.circular(36),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.menu_open_rounded,
                            color: Colors.white70, size: 26),
                        onPressed: () {},
                      ),
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text("ST ",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  fontStyle: FontStyle.italic,
                                  letterSpacing: 0.5)),
                          Text("CARPOOL",
                              style: TextStyle(
                                  color: Color(0xFF2196F3),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5)),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.settings_outlined,
                            color: Colors.white70, size: 24),
                        onPressed: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      const Color(0xFF2196F3).withOpacity(0.4),
                                  blurRadius: 20,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: CustomPaint(
                              painter: XPCircularPainter(progress: 0.72),
                            ),
                          ),
                          const CircleAvatar(
                            radius: 41,
                            backgroundColor: Color(0xFF0A366F),
                            child: CircleAvatar(
                              radius: 37,
                              backgroundColor: Colors.white30,
                              backgroundImage:
                                  AssetImage('assets/images/profile.png'),
                            ),
                          ),
                          Positioned(
                            bottom: 1,
                            right: 1,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2196F3),
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: const [
                                  BoxShadow(
                                      color: Colors.black26, blurRadius: 4)
                                ],
                              ),
                              child: const Text("Lvl 2",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                          Positioned(
                            bottom: 4,
                            right: 4,
                            child: Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: const Color(0xFF0A366F), width: 2),
                              ),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Jyoti Pundir",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.3),
                            ),
                            const Text(
                              "ST Employee • Design Team",
                              style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: Colors.white.withOpacity(0.2)),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.verified_rounded,
                                      color: Color(0xFF4CAF50), size: 13),
                                  SizedBox(width: 6),
                                  Text("Verified Executive Rider",
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.07),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withOpacity(0.12)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("CORPORATE PERFORMANCE",
                                  style: TextStyle(
                                      color: Colors.white.withOpacity(0.5),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.6)),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Text("Rank #27",
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w900)),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF4CAF50)
                                          .withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text("Top 8%",
                                        style: TextStyle(
                                            color: Color(0xFF81C784),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w900)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              const Row(
                                children: [
                                  Text("Seedling Tier ",
                                      style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500)),
                                  Icon(Icons.spa_rounded,
                                      color: Color(0xFF81C784), size: 15),
                                ],
                              ),
                              const SizedBox(height: 16),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: const LinearProgressIndicator(
                                  value: 0.72,
                                  minHeight: 6,
                                  backgroundColor: Color(0xFF03234B),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Color(0xFF2196F3)),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text("280 / 400 XP",
                                      style: TextStyle(
                                          color: Colors.white60,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500)),
                                  Text(
                                    "72%",
                                    style: TextStyle(
                                      color: const Color(0xFF2196F3),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                      shadows: [
                                        Shadow(
                                          color: const Color(0xFF2196F3)
                                              .withOpacity(0.5),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(Icons.lock_open_rounded,
                                      color: const Color(0xFFFFB300)
                                          .withOpacity(0.8),
                                      size: 12),
                                  const SizedBox(width: 4),
                                  Text(
                                    "120 XP needed to unlock ",
                                    style: TextStyle(
                                        color: Colors.white.withOpacity(0.6),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600),
                                  ),
                                  const Text(
                                    "🚴 Green Rider",
                                    style: TextStyle(
                                        color: Color(0xFFFFB300),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Container(
                          width: 70,
                          height: 80,
                          decoration: BoxDecoration(
                            color: const Color(0xFF03234B),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: const Color(0xFFFFB300), width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    const Color(0xFFFFB300).withOpacity(0.35),
                                blurRadius: 14,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.emoji_events_rounded,
                                  color: Color(0xFFFFB300), size: 28),
                              SizedBox(height: 2),
                              Text("ELITE 1",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900)),
                              Text("TOP 8%",
                                  style: TextStyle(
                                      color: Color(0xFFFFB300),
                                      fontSize: 8,
                                      fontWeight: FontWeight.w700)),
                            ],
                          ),
                        )
                      ],
                    ),
                  )
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 8,
                        offset: const Offset(0, 3))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Text("RIDER EVOLUTION JOURNEY",
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0A366F),
                              letterSpacing: 0.5)),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(_journeyStages.length, (index) {
                        final stage = _journeyStages[index];
                        return Expanded(
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: stage["isCurrent"]
                                            ? const Color(0xFF2196F3)
                                            : (stage["isUnlocked"]
                                                ? const Color(0xFFE8F5E9)
                                                : const Color(0xFFF5F5F5)),
                                        border: Border.all(
                                          color: stage["isCurrent"]
                                              ? const Color(0xFF0A366F)
                                              : Colors.transparent,
                                          width: 2,
                                        ),
                                        boxShadow: stage["isCurrent"]
                                            ? [
                                                BoxShadow(
                                                    color:
                                                        const Color(0xFF2196F3)
                                                            .withOpacity(0.4),
                                                    blurRadius: 6,
                                                    spreadRadius: 1)
                                              ]
                                            : null,
                                      ),
                                      child: Center(
                                        child: Opacity(
                                          opacity: stage["isUnlocked"] ||
                                                  stage["isCurrent"]
                                              ? 1.0
                                              : 0.4,
                                          child: Text(
                                            stage["icon"],
                                            style: const TextStyle(
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      stage["name"],
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: stage["isCurrent"]
                                            ? FontWeight.w900
                                            : FontWeight.bold,
                                        color: stage["isCurrent"]
                                            ? const Color(0xFF2196F3)
                                            : (stage["isUnlocked"]
                                                ? Colors.black87
                                                : Colors.black38),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (index < _journeyStages.length - 1)
                                Container(
                                  width: 12,
                                  height: 2,
                                  color: _journeyStages[index + 1]["isUnlocked"]
                                      ? const Color(0xFF4CAF50)
                                      : const Color(0xFFE0E0E0),
                                ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 8,
                          offset: const Offset(0, 3))
                    ]),
                child: Row(
                  children: ["DAY", "WEEK", "MONTH", "YEAR"].map((period) {
                    bool isActive = _selectedPeriod == period;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedPeriod = period),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeInOut,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isActive
                                ? const Color(0xFF0A366F)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            period,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: isActive ? Colors.white : Colors.black54,
                              fontSize: 11,
                              fontWeight:
                                  isActive ? FontWeight.bold : FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Company Leaderboard Standings",
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF03234B))),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 165,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      children: [
                        _buildMassiveLeaderboardCard(
                            "Shared Rides",
                            "#4",
                            "Top 5%",
                            "↗ +2 Rank",
                            const Color(0xFFFFB300),
                            Icons.emoji_events_rounded),
                        _buildMassiveLeaderboardCard(
                            "Fuel Saved",
                            "#8",
                            "Top 5%",
                            "↗ Top 5%",
                            const Color(0xFFFF9800),
                            Icons.local_gas_station_rounded),
                        _buildMassiveLeaderboardCard(
                            "Participation",
                            "#3",
                            "Master Tier",
                            "↗ Top 8%",
                            const Color(0xFF2196F3),
                            Icons.bolt_rounded),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.95,
                children: [
                  _buildColorfulGradientMetricCard(
                      "Fuel Saved",
                      currentMetrics["fuel"]!,
                      currentMetrics["fuelSub"]!,
                      currentMetrics["fuelIsGood"]!,
                      const [Color(0xFFFFF3E0), Color(0xFFFFCC80)],
                      const Color(0xFFE65100),
                      Icons.local_gas_station_rounded),
                  _buildColorfulGradientMetricCard(
                      "Money Saved",
                      currentMetrics["money"]!,
                      currentMetrics["moneySub"]!,
                      currentMetrics["moneyIsGood"]!,
                      const [Color(0xFFE8F5E9), Color(0xFFA5D6A7)],
                      const Color(0xFF1B5E20),
                      Icons.account_balance_wallet_rounded),
                  _buildColorfulGradientMetricCard(
                      "CO₂ Reduced",
                      currentMetrics["co2"]!,
                      currentMetrics["co2Sub"]!,
                      currentMetrics["co2IsGood"]!,
                      const [Color(0xFF1A237E), Color(0xFF3F51B5)],
                      Colors.white,
                      Icons.cloud_done_rounded,
                      isDarkTheme: true),
                  _buildColorfulGradientMetricCard(
                      "Green Credits",
                      currentMetrics["credits"]!,
                      currentMetrics["creditsSub"]!,
                      currentMetrics["creditsIsGood"]!,
                      const [Color(0xFFF3E5F5), Color(0xFFCE93D8)],
                      const Color(0xFF4A148C),
                      Icons.stars_rounded),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                        color: const Color(0xFF1B5E20).withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("ENVIRONMENTAL IMPACT HUB",
                        style: TextStyle(
                            color: Color(0xFFA5D6A7),
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.forest_rounded,
                            color: Color(0xFF81C784), size: 28),
                        const SizedBox(width: 12),
                        Text(currentMetrics["trees"]!,
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Colors.white)),
                      ],
                    ),
                    const Divider(color: Colors.white24, height: 20),
                    Row(
                      children: [
                        const Icon(Icons.directions_car_rounded,
                            color: Color(0xFF81C784), size: 28),
                        const SizedBox(width: 12),
                        Text("${currentMetrics["km"]} Solo Driving Avoided",
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.white)),
                      ],
                    ),
                    const Divider(color: Colors.white24, height: 20),
                    Row(
                      children: [
                        const Icon(Icons.local_gas_station_rounded,
                            color: Color(0xFF81C784), size: 28),
                        const SizedBox(width: 12),
                        Text("${currentMetrics["fuel"]} Conservation Volume",
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.white)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.01),
                          blurRadius: 6,
                          offset: const Offset(0, 3))
                    ]),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF4CAF50).withOpacity(0.1)),
                      child: const Icon(Icons.local_fire_department_rounded,
                          color: Color(0xFF4CAF50), size: 26),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Green Streak Log",
                              style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold)),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text("${currentMetrics['streak']} ",
                                  style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF03234B))),
                              const Text("Consecutive Days",
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.black45,
                                      fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: List.generate(4, (index) {
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(
                              shape: BoxShape.circle, color: Color(0xFF4CAF50)),
                          child: const Icon(Icons.check,
                              color: Colors.white, size: 11),
                        );
                      }),
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text("Earned & Locked Achievements",
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF03234B))),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 115,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    children: [
                      _buildMassiveVaultBadge("🥇 Genesis",
                          const Color(0xFF4CAF50), Icons.spa_rounded, true),
                      _buildMassiveVaultBadge(
                          "🟠 Streak Pro",
                          const Color(0xFFFF5722),
                          Icons.local_fire_department_rounded,
                          true),
                      _buildMassiveVaultBadge(
                          "🔵 Commuter",
                          const Color(0xFF2196F3),
                          Icons.directions_car_rounded,
                          true),
                      _buildMassiveVaultBadge("🔒 Shield",
                          const Color(0xFF009688), Icons.shield_rounded, false),
                      _buildMassiveVaultBadge(
                          "🔒 Master",
                          const Color(0xFF9C27B0),
                          Icons.workspace_premium_rounded,
                          false),
                    ],
                  ),
                )
              ],
            ),
            const SizedBox(height: 18),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text("🎁 Available Rewards",
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF03234B))),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 65,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _availableRewards.length,
                    itemBuilder: (context, index) {
                      final item = _availableRewards[index];
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: item["color"],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Text(item["icon"],
                                style: const TextStyle(fontSize: 24)),
                            const SizedBox(width: 12),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item["title"],
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                        color: item["textColor"])),
                                Text(item["desc"],
                                    style: TextStyle(
                                        fontSize: 10,
                                        color:
                                            item["textColor"].withOpacity(0.7),
                                        fontWeight: FontWeight.w500)),
                              ],
                            )
                          ],
                        ),
                      );
                    },
                  ),
                )
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildMassiveLeaderboardCard(
      String title,
      String rankValue,
      String topPercent,
      String velocityLabel,
      Color accentColor,
      IconData badgeIcon) {
    return Container(
      width: 145,
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(badgeIcon, color: accentColor, size: 22),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6)),
                child: Text(topPercent,
                    style: TextStyle(
                        color: accentColor,
                        fontSize: 8,
                        fontWeight: FontWeight.w900)),
              )
            ],
          ),
          Text(rankValue,
              style: const TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF03234B),
                  height: 0.9)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black87,
                      fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(velocityLabel,
                  style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF2E7D32),
                      fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildColorfulGradientMetricCard(
      String title,
      String mainValue,
      String subLabel,
      bool isPositiveTrend,
      List<Color> gradientColors,
      Color assetColor,
      IconData dynamicIcon,
      {bool isDarkTheme = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
              color: gradientColors.last.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: isDarkTheme
                        ? Colors.white24
                        : Colors.white.withOpacity(0.6),
                    shape: BoxShape.circle),
                child: Icon(dynamicIcon, color: assetColor, size: 20),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    subLabel,
                    style: TextStyle(
                        color: isPositiveTrend
                            ? const Color(0xFF2E7D32)
                            : const Color(0xFFC62828),
                        fontSize: 11,
                        fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                      color: isDarkTheme ? Colors.white70 : Colors.black54,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(mainValue,
                  style: TextStyle(
                      color:
                          isDarkTheme ? Colors.white : const Color(0xFF03234B),
                      fontSize: 24,
                      fontWeight: FontWeight.w900)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildMassiveVaultBadge(
      String name, Color coreColor, IconData icon, bool isUnlocked) {
    return Container(
      width: 90,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isUnlocked
                  ? Colors.white
                  : const Color(0xFFE0E0E0).withOpacity(0.4),
              shape: BoxShape.circle,
              border: Border.all(
                  color: isUnlocked
                      ? coreColor.withOpacity(0.5)
                      : Colors.grey.withOpacity(0.3),
                  width: 2),
              boxShadow: isUnlocked
                  ? [
                      BoxShadow(
                          color: coreColor.withOpacity(0.12),
                          blurRadius: 8,
                          offset: const Offset(0, 3))
                    ]
                  : null,
            ),
            child: Icon(isUnlocked ? icon : Icons.lock_outline_rounded,
                color: isUnlocked ? coreColor : Colors.black26, size: 28),
          ),
          const SizedBox(height: 6),
          Text(name,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 11,
                  color: isUnlocked ? Colors.black87 : Colors.black38,
                  fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class XPCircularPainter extends CustomPainter {
  final double progress;
  XPCircularPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 6) / 2;

    final basePaint = Paint()
      ..color = Colors.white.withOpacity(0.15)
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke;

    final activeStrokePaint = Paint()
      ..shader =
          const LinearGradient(colors: [Color(0xFF2196F3), Color(0xFF4CAF50)])
              .createShader(Rect.fromCircle(center: center, radius: radius))
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, basePaint);
    double sweepRadianAngle = 2 * 3.141592653589793 * progress;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius),
        -3.141592653589793 / 2, sweepRadianAngle, false, activeStrokePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
