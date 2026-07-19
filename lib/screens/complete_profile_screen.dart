import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'commute_phase_screen.dart';
import 'main_navigation_screen.dart';

class VehicleForm {
  final TextEditingController vehicleNumberController = TextEditingController();
  final TextEditingController vehicleNameController = TextEditingController();
  final TextEditingController vehicleColorController = TextEditingController();
  final TextEditingController maxSeatsController = TextEditingController();
  String? vehicleType;
}

class CompleteProfileScreen extends StatefulWidget {
  final String email;

  const CompleteProfileScreen({
    super.key,
    required this.email,
  });

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  static const String baseUrl = "https://carpool-backend-uwvg.onrender.com";

  final phoneController = TextEditingController();
  final List<VehicleForm> vehicles = [
    VehicleForm(),
  ];

  late TextEditingController firstNameController;
  late TextEditingController lastNameController;

  String? department;
  String? gender;
  String commuteRole = "co_rider";

  final departments = [
    "DTIT",
    "Embedded",
    "HR",
    "Finance",
    "Operations",
    "Intern",
    "Other",
  ];
  final vehicleTypes = [
    "Petrol",
    "Diesel",
    "CNG",
    "Electric",
    "Hybrid",
  ];
  final genders = [
    "Male",
    "Female",
    "Other",
  ];

  @override
  void initState() {
    super.initState();

    final emailPart = widget.email.split("@").first;
    final nameParts = emailPart.split(".");

    firstNameController = TextEditingController(
      text: nameParts.isNotEmpty ? _capitalize(nameParts[0]) : "",
    );

    lastNameController = TextEditingController(
      text: nameParts.length > 1 ? _capitalize(nameParts[1]) : "",
    );
  }

  String _capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }

  Future<void> saveProfile() async {
    if (firstNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your first name")),
      );
      return;
    }

    if (lastNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your last name")),
      );
      return;
    }

    if (department == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a department")),
      );
      return;
    }

    // 🔴 FIXED: Added proper scoping braces here to fix code-flow execution bypass
    if (commuteRole == "rider" || commuteRole == "both") {
      for (final vehicle in vehicles) {
        if (vehicle.vehicleNumberController.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Please enter vehicle number")),
          );
          return;
        }

        if (vehicle.vehicleNameController.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Please enter vehicle name")),
          );
          return;
        }

        if (vehicle.vehicleType == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Please select vehicle type")),
          );
          return;
        }

        if (vehicle.vehicleColorController.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Please enter vehicle color")),
          );
          return;
        }

        if (vehicle.maxSeatsController.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Please enter max seats")),
          );
          return;
        }
      }
    }

    print("COMPLETE PROFILE API CALLED");

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/auth/complete-profile"),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode(
          {
            "email": widget.email,
            "first_name": firstNameController.text.trim(),
            "last_name": lastNameController.text.trim(),
            "department": department,
            "gender": gender,
            "phone_number": phoneController.text.trim(),
            "profile_photo": null,
            "vehicles": commuteRole == "rider" || commuteRole == "both"
                ? vehicles.map((vehicle) {
                    return {
                      "vehicle_number":
                          vehicle.vehicleNumberController.text.trim(),
                      "vehicle_name": vehicle.vehicleNameController.text.trim(),
                      "vehicle_type": vehicle.vehicleType,
                      "vehicle_color":
                          vehicle.vehicleColorController.text.trim(),
                      "max_seats":
                          int.tryParse(vehicle.maxSeatsController.text) ?? 4,
                    };
                  }).toList()
                : [],
          },
        ),
      );

      print(response.statusCode);
      print(response.body);

      if (response.statusCode == 200 && mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => const CommutePhaseScreen(),
          ),
          (route) => false,
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text("Failed to save profile: ${response.statusCode}")),
        );
      }
    } catch (e) {
      print("🚨 Error saving profile: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Network error, please try again")),
        );
      }
    }
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();

    for (final vehicle in vehicles) {
      vehicle.vehicleNumberController.dispose();
      vehicle.vehicleNameController.dispose();
      vehicle.vehicleColorController.dispose();
      vehicle.maxSeatsController.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Complete Profile",
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Color.fromARGB(255, 13, 59, 99),
              ),
            ),
            const SizedBox(height: 10),
            const Text("Just a few more details"),
            const SizedBox(height: 30),
            const Text(
              "User Details",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color.fromARGB(255, 13, 59, 99),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: firstNameController,
              decoration: InputDecoration(
                labelText: "First Name",
                labelStyle: const TextStyle(
                  color: Color.fromARGB(255, 13, 59, 99),
                  fontWeight: FontWeight.w600,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: Color.fromARGB(255, 13, 59, 99),
                    width: 1.5,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: lastNameController,
              decoration: InputDecoration(
                labelText: "Last Name",
                labelStyle: const TextStyle(
                  color: Color.fromARGB(255, 13, 59, 99),
                  fontWeight: FontWeight.w600,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: Color.fromARGB(255, 13, 59, 99),
                    width: 1.5,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              dropdownColor: Colors.white,
              iconEnabledColor: const Color.fromARGB(255, 13, 59, 99),
              value: department,
              items: departments
                  .map(
                    (e) => DropdownMenuItem(
                      value: e,
                      child: Text(e),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  department = value;
                });
              },
              decoration: InputDecoration(
                labelText: "Department",
                labelStyle: const TextStyle(
                  color: Color.fromARGB(255, 13, 59, 99),
                  fontWeight: FontWeight.w600,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: Color.fromARGB(255, 13, 59, 99),
                    width: 1.5,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: "Phone Number (Optional)",
                labelStyle: const TextStyle(
                  color: Color.fromARGB(255, 13, 59, 99),
                  fontWeight: FontWeight.w600,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: Color.fromARGB(255, 13, 59, 99),
                    width: 1.5,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: gender,
              dropdownColor: Colors.white,
              iconEnabledColor: const Color.fromARGB(255, 13, 59, 99),
              items: genders
                  .map(
                    (e) => DropdownMenuItem(
                      value: e,
                      child: Text(e),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  gender = value;
                });
              },
              decoration: InputDecoration(
                labelText: "Gender",
                labelStyle: const TextStyle(
                  color: Color.fromARGB(255, 13, 59, 99),
                  fontWeight: FontWeight.w600,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: Color.fromARGB(255, 13, 59, 99),
                    width: 1.5,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              "Commute Preference",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color.fromARGB(255, 13, 59, 99),
              ),
            ),
            const SizedBox(height: 15),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: "rider",
                  label: Text("Rider"),
                  icon: Icon(Icons.drive_eta),
                ),
                ButtonSegment(
                  value: "co_rider",
                  label: Text("Co-Rider"),
                  icon: Icon(Icons.person),
                ),
                ButtonSegment(
                  value: "both",
                  label: Text("Both"),
                  icon: Icon(Icons.swap_horiz),
                ),
              ],
              selected: {commuteRole},
              onSelectionChanged: (value) {
                setState(() {
                  commuteRole = value.first;
                });
              },
            ),
            const SizedBox(height: 35),
            if (commuteRole == "rider" || commuteRole == "both") ...[
              const Divider(),
              const SizedBox(height: 20),
              const Text(
                "Vehicle Details",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 13, 59, 99),
                ),
              ),
              const SizedBox(height: 20),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: vehicles.length,
                itemBuilder: (context, index) {
                  final vehicle = vehicles[index];

                  return Card(
                    margin: const EdgeInsets.only(bottom: 20),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            "Vehicle ${index + 1}",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color.fromARGB(255, 13, 59, 99),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: vehicle.vehicleNumberController,
                            decoration: const InputDecoration(
                              labelText: "Vehicle Number",
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: vehicle.vehicleNameController,
                            decoration: const InputDecoration(
                              labelText: "Vehicle Name",
                            ),
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            value: vehicle.vehicleType,
                            items: vehicleTypes
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                vehicle.vehicleType = value;
                              });
                            },
                            decoration: const InputDecoration(
                              labelText: "Vehicle Type",
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: vehicle.vehicleColorController,
                            decoration: const InputDecoration(
                              labelText: "Vehicle Color",
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: vehicle.maxSeatsController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: "Max Seats",
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    vehicles.add(VehicleForm());
                  });
                },
                style: TextButton.styleFrom(
                  foregroundColor: const Color.fromARGB(255, 13, 59, 99),
                ),
                icon: const Icon(Icons.add),
                label: const Text("Add Another Vehicle"),
              ),
            ],
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 13, 59, 99),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  "Save Profile",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
