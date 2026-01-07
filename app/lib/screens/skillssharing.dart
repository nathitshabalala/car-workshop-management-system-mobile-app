import 'package:flutter/material.dart';

class SkillsSharingScreen extends StatefulWidget {
  const SkillsSharingScreen({super.key});

  @override
  _SkillsSharingScreenState createState() => _SkillsSharingScreenState();
}

class _SkillsSharingScreenState extends State<SkillsSharingScreen> {
  List<Map<String, dynamic>> vehicles = [];
  Map<String, dynamic>? selectedVehicle;
  List<Map<String, dynamic>> vehicleSkills = [];
  bool isLoading = false;
  TextEditingController searchController = TextEditingController();

  Future<void> searchVehicles(String query) async {
    setState(() {
      isLoading = true;
    });
    // API call logic
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      vehicles = [
        {'id': 1, 'name': 'Toyota Accent'},
        {'id': 2, 'name': 'Golf 8 GTI'},
        {'id': 3, 'name': 'Nissan GTR'},
      ]
          .where((vehicle) =>
              vehicle['name']
                  ?.toString()
                  .toLowerCase()
                  .contains(query.toLowerCase()) ??
              false)
          .toList();
      isLoading = false;
    });
  }

  Future<void> fetchVehicleSkills(int vehicleId) async {
    setState(() {
      isLoading = true;
    });
    // Reading skills
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      vehicleSkills = [
        {
          'name': 'Engine Diagnostics',
          'details': 'Use a diagnostics device to get detailed diagnostics',
          'steps': [
            'Step 1: Connect the diagnostic device to the vehicle.',
            'Step 2: Turn on the vehicle and open the diagnostics tool.',
            'Step 3: Read the error codes and interpret them.',
            'Step 4: Reset the codes if needed.'
          ]
        },
        {
          'name': 'Brake System Repair',
          'details': 'Remove brakes with ease',
          'steps': [
            'Step 1: Lift the vehicle using a hydraulic jack.',
            'Step 2: Remove the wheel and access the brake system.',
            'Step 3: Disconnect the brake caliper and pads.',
            'Step 4: Replace with new parts and reassemble.'
          ]
        },
        {
          'name': 'Transmission Service',
          'details': 'How to lower transmission',
          'steps': [
            'Step 1: Secure the vehicle and access the transmission.',
            'Step 2: Drain the transmission fluid.',
            'Step 3: Remove the transmission and inspect the components.',
            'Step 4: Refill the fluid and test for proper function.'
          ]
        },
        {
          'name': 'Electrical Troubleshooting',
          'details': 'Fixing wiring issues',
          'steps': [
            'Step 1: Inspect all wires for damage or wear.',
            'Step 2: Use a multimeter to check for continuity.',
            'Step 3: Replace damaged wires.',
            'Step 4: Test the system to ensure it is functioning properly.'
          ]
        },
        {
          'name': 'Suspension Repair',
          'details': 'Suspension maintenance',
          'steps': [
            'Step 1: Lift the vehicle and remove the wheels.',
            'Step 2: Inspect the suspension components for damage.',
            'Step 3: Replace worn-out parts.',
            'Step 4: Reassemble and test the suspension.'
          ]
        },
      ];
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1F44),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Skills Sharing',
          style: TextStyle(
            color: Color(0xFFF5F5F5),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            color: const Color(0xFFC0C0C0),
            onPressed: () {},
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              style: const TextStyle(color: Color(0xFFF5F5F5)),
              decoration: InputDecoration(
                hintText: 'Search for a vehicle',
                hintStyle: const TextStyle(color: Color(0xFFC0C0C0)),
                prefixIcon: const Icon(Icons.search, color: Color(0xFFC0C0C0)),
                filled: true,
                fillColor: const Color(0xFF1C3A6E),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (value) => searchVehicles(value),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: isLoading
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFF007AFF)),
                    )
                  : selectedVehicle == null
                      ? VehicleList(
                          vehicles: vehicles,
                          onVehicleSelected: (vehicle) {
                            setState(() {
                              selectedVehicle = vehicle;
                              fetchVehicleSkills(vehicle['id']);
                            });
                          },
                        )
                      : SkillsList(
                          vehicle: selectedVehicle!,
                          skills: vehicleSkills,
                          onBack: () {
                            setState(() {
                              selectedVehicle = null;
                              vehicleSkills.clear();
                            });
                          },
                          onSkillSelected: (skill) {
                            showSkillDetails(context, skill);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  void showSkillDetails(BuildContext context, Map<String, dynamic> skill) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1C3A6E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  skill['name'],
                  style: const TextStyle(
                    color: Color(0xFFF5F5F5),
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  skill['details'],
                  style: const TextStyle(
                    color: Color(0xFFC0C0C0),
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Steps:',
                  style: TextStyle(
                    color: Color(0xFFF5F5F5),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                ...List.generate(skill['steps'].length, (index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: const Color(0xFF007AFF),
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            skill['steps'][index],
                            style: const TextStyle(
                              color: Color(0xFFC0C0C0),
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007AFF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Center(
                    child: Text(
                      'Close',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class VehicleList extends StatelessWidget {
  final List<Map<String, dynamic>> vehicles;
  final Function(Map<String, dynamic>) onVehicleSelected;

  const VehicleList(
      {super.key, required this.vehicles, required this.onVehicleSelected});

  @override
  Widget build(BuildContext context) {
    return vehicles.isEmpty
        ? const Center(
            child: Text(
              'No vehicles found',
              style: TextStyle(color: Color(0xFFF5F5F5)),
            ),
          )
        : ListView.builder(
            itemCount: vehicles.length,
            itemBuilder: (context, index) {
              return Card(
                color: const Color(0xFF1C3A6E),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  title: Text(
                    vehicles[index]['name'],
                    style: const TextStyle(color: Color(0xFFF5F5F5)),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios,
                      color: Color(0xFFC0C0C0)),
                  onTap: () => onVehicleSelected(vehicles[index]),
                ),
              );
            },
          );
  }
}

class SkillsList extends StatelessWidget {
  final Map<String, dynamic> vehicle;
  final List<Map<String, dynamic>> skills;
  final VoidCallback onBack;
  final Function(Map<String, dynamic>) onSkillSelected;

  const SkillsList({
    super.key,
    required this.vehicle,
    required this.skills,
    required this.onBack,
    required this.onSkillSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Color(0xFFF5F5F5)),
              onPressed: onBack,
            ),
            Text(
              vehicle['name'],
              style: const TextStyle(
                color: Color(0xFFF5F5F5),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Expanded(
          child: skills.isEmpty
              ? const Center(
                  child: Text(
                    'No skills found for this vehicle',
                    style: TextStyle(color: Color(0xFFF5F5F5)),
                  ),
                )
              : ListView.builder(
                  itemCount: skills.length,
                  itemBuilder: (context, index) {
                    return Card(
                      color: const Color(0xFF1C3A6E),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        leading:
                            const Icon(Icons.build, color: Color(0xFF007AFF)),
                        title: Text(
                          skills[index]['name'],
                          style: const TextStyle(color: Color(0xFFF5F5F5)),
                        ),
                        onTap: () => onSkillSelected(skills[index]),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
