import 'package:app/screens/appointmentmanagement.dart';
import 'package:app/screens/carmanagement.dart';
import 'package:app/screens/profilemanagement.dart';
import 'package:app/screens/servicerequest.dart';
import 'package:app/widgets/dashboard/car_details.dart';
import 'package:app/widgets/service/recomended_service.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';

import '../models/CarHealth.dart';
import '../widgets/dashboard/car_health.dart';
import 'servicetracking.dart';

class CarDashboard extends StatefulWidget {
  final int userId;

  const CarDashboard({super.key, required this.userId});

  @override
  _CarDashboardState createState() => _CarDashboardState();
}

class _CarDashboardState extends State<CarDashboard> {
  int defaultCarId = 0;
  String carName = "Loading...";
  bool _isLoading = true;
  String carImage =
      "assets/images/2023-BMW-X6-xDrive40i.png"; // Placeholder image
  String carMake = "";
  String carModel = "";
  int carYear = 0;
  String reg_no = "";

  int carHealthId = 0;
  int odometer = 0;
  int batteryHealth = 0;
  int tireHealth = 0;
  int oilLevel = 0;
  int brakePads = 0;
  int airFilter = 0;
  String lastUpdated = "-";
  int notificationCount = 0;

  late final CarHealth carHealth = CarHealth(
      id: carHealthId,
      odometer: odometer,
      battery: batteryHealth,
      tires: tireHealth,
      oilLevel: oilLevel,
      brakePads: brakePads,
      airFilter: airFilter,
      lastUpdated: DateTime.now());

//Fetch Car Health
  Future<void> fetchCarHealth() async {
    if (defaultCarId != 0) {
      final response = await http.get(
        Uri.parse(
            'http://192.168.109.100:8000/api/carhealth/${defaultCarId}/carhealth/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> JsonData = jsonDecode(response.body);
        if (JsonData.isEmpty) {
          print('Is Empty:');
        } else if (JsonData.isNotEmpty && mounted) {
          final data = JsonData[0];

          setState(() {
            carHealthId = data['id'];
            odometer = data['odometer'];
            batteryHealth = data['battery'];
            tireHealth = data['tires'];
            oilLevel = data['oilLevel'];
            brakePads = data['brakePads'];
            airFilter = data['airFilter'];
            lastUpdated = data['last_updated'];
          });
        }
      } else if (response.statusCode == 404) {}
    }
  }

  //Get Notification Count
  Future<void> fetchNotifications() async {
    try {
      final response = await http.get(Uri.parse(
          'http://192.168.109.100:8000/api/services/user/${widget.userId}/latest_service/'));

      if (response.statusCode == 200) {
        Map<String, dynamic> responseData = jsonDecode(response.body);
        List<dynamic> services = responseData['latest_services'];

        // Check for 'In Progress' service first
        var inProgressService = services.firstWhere(
          (service) => service['status'] == 'In Progress',
          orElse: () => null,
        );
        // Step 2: If no 'In Progress' service is found, check for the latest service by date
        var latestService;
        if (inProgressService == null) {
          latestService = services.firstWhere(
            (service) => service['status'] == 'Completed',
          );
        } else {
          latestService = inProgressService;
        }

        if (inProgressService != null || latestService != null) {
          final serviceId = inProgressService['id'];

          final reportResponse = await http.get(Uri.parse(
              'http://192.168.109.100:8000/api/servicereport/service-reports/by-service/$serviceId/'));

          if (reportResponse.statusCode == 200) {
            // Parse the JSON string into a Map
            List<dynamic> parsedData = json.decode(reportResponse.body);

            for (var serviceReport in parsedData) {
              List<dynamic> taskReports = serviceReport['task_reports'];
              int taskReportCount = taskReports.length;
              setState(() {
                notificationCount = taskReportCount;
              });
              print(
                  'Service ID: ${serviceReport['id']}, Task Reports Count: $taskReportCount');
            }
          }
        }
      }
    } catch (e) {}
  }

  //Get Service Request that are in progress or Latest
  Future<void> checkLatestServiceStatus() async {
    try {
      final response = await http.get(Uri.parse(
          'http://192.168.109.100:8000/api/services/user/${widget.userId}/latest_service/'));

      if (response.statusCode == 200) {
        Map<String, dynamic> responseData = jsonDecode(response.body);
        List<dynamic> services = responseData['latest_services'];

        // Check for 'In Progress' service first
        var inProgressService = services.firstWhere(
          (service) => service['status'] == 'In Progress',
          orElse: () => null,
        );
        // Step 2: If no 'In Progress' service is found, check for the latest service by date
        var latestService;
        if (inProgressService == null) {
          latestService = services.firstWhere(
            (service) => service['status'] == 'Completed',
          );
        } else {
          latestService = inProgressService;
        }

        if (inProgressService == null && latestService == null) {
          _showErrorDialog(
              context, "You currently don't have service jobs to track");
          return;
        }

        if (inProgressService != null) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => ServiceTrackingScreen(
                userId: widget.userId,
                serviceId: inProgressService['id'],
                carId: defaultCarId,
              ),
            ),
          );
          return;
        } else if (latestService != null) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => ServiceTrackingScreen(
                userId: widget.userId,
                serviceId: latestService['id'],
                carId: defaultCarId,
              ),
            ),
          );
          return;
        }

        // If no 'In Progress' service, check for 'Requested' service
        services.firstWhere(
          (service) => service['status'] == 'Requested',
          orElse: () => null,
        );

        // If no 'In Progress' or 'Requested' services, stay on current screen
        setState(() {
          _isLoading = false;
        });
      } else {
                  _showErrorDialog(
              context, "You currently don't have service jobs to track");
          return;
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Error fetching services: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    fetchDefaultCar();
    fetchCarHealth();
    fetchNotifications();
  }

  void _onItemTapped(int index) {
    switch (index) {
      case 0:
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(
        //     builder: (context) => CarDashboard(userId: widget.userId),
        //   ),
        // );
        break;
      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ServiceRequestScreen(
              userId: widget.userId,
              selectedService: null,
            ),
          ),
        );
        break;
      case 2:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                AppointmentManagementScreen(userId: widget.userId),
          ),
        );
        break;
      case 3:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ProfileManagementScreen(userId: widget.userId),
          ),
        );
        break;
    }
  }

  Future<void> fetchDefaultCar() async {
    final response = await http.get(
      Uri.parse(
          'http://192.168.109.100:8000/api/cars/user/${widget.userId}/default_car/'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data.isEmpty) {
        //If no car is found, navigate to the CarManagementScreen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => CarManagementScreen(userId: widget.userId),
          ),
        );
      } else {
        setState(() {
          defaultCarId = data['id'];
          carName =
              "${data['predefined_car']['make']} ${data['predefined_car']['model']}";
          carMake = data['predefined_car']['make'];
          carModel = data['predefined_car']['model'];
          carYear = data['predefined_car']['year'];
          reg_no = data['reg_no'];
          carImage = data['predefined_car']['image'] ?? carImage;
        });
      }
    } else if (response.statusCode == 404) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color(0xFF0A1F44), // Midnight Blue
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          carName,
          style: const TextStyle(
            color: Color(0xFFF5F5F5), // White Smoke
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              MdiIcons.carInfo,
              size: 50,
              color: Colors.red[900],
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      CarManagementScreen(userId: widget.userId),
                ),
              );
            },
          ),
          Stack(
            children: <Widget>[
              IconButton(
                icon: Icon(
                  Icons.notifications,
                  color: Colors.yellow[800],
                  size: 40,
                ),
                onPressed: () {
                  checkLatestServiceStatus();
                },
              ),
              if (notificationCount > 0)
                Positioned(
                  right: 11,
                  top: 11,
                  child: Container(
                    padding: EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      '$notificationCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CarImageSection(carImage: carImage),
            const SizedBox(height: 20),
            CarDetailsSection(
              carMake: carMake,
              carModel: carModel,
              carYear: carYear,
              reg_no: reg_no,
            ),
            const SizedBox(height: 20),
            HealthOverviewSection(
                key: ValueKey(defaultCarId),
                defaultCarId: defaultCarId,
                userId: widget.userId),
            const SizedBox(height: 20),
            RecommendedServicesSection(
              userId: widget.userId,
              carHealth: carHealth,
              defaultCarId: defaultCarId,
            ),
          ],
        ),
      ),
    );
  }
}

class CarImageSection extends StatelessWidget {
  final String carImage;

  const CarImageSection({super.key, required this.carImage});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: carImage.startsWith('http')
          ? Image.network(
              carImage,
              height: 100,
              errorBuilder: (context, error, stackTrace) {
                return Image.asset(
                  'assets/images/placeholder.png',
                  height: 100,
                );
              },
            )
          : Image.asset(
              carImage,
              height: 150,
            ),
    );
  }
}

class HealthOverviewSection extends StatefulWidget {
  final int userId;
  final int defaultCarId;

  const HealthOverviewSection(
      {super.key, required this.defaultCarId, required this.userId});

  @override
  _HealthOverviewSectionState createState() => _HealthOverviewSectionState();
}

class _HealthOverviewSectionState extends State<HealthOverviewSection> {
  int carHealthId = 0;
  int odometer = 0;
  int batteryHealth = 0;
  int tireHealth = 0;
  int oilLevel = 0;
  int brakePads = 0;
  int airFilter = 0;
  String lastUpdated = "-";

  late final CarHealth carHealth = CarHealth(
      id: carHealthId,
      odometer: odometer,
      battery: batteryHealth,
      tires: tireHealth,
      oilLevel: oilLevel,
      brakePads: brakePads,
      airFilter: airFilter,
      lastUpdated: DateTime.now());

  @override
  void initState() {
    super.initState();
    fetchCarHealth();
  }

//Fetch Car Health
  Future<void> fetchCarHealth() async {
    if (widget.defaultCarId != 0) {
      final response = await http.get(
        Uri.parse(
            'http://192.168.109.100:8000/api/carhealth/${widget.defaultCarId}/carhealth/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> JsonData = jsonDecode(response.body);
        if (JsonData.isEmpty) {
          print('Is Empty:');
        } else if (JsonData.isNotEmpty && mounted) {
          final data = JsonData[0];

          setState(() {
            carHealthId = data['id'];
            odometer = data['odometer'];
            batteryHealth = data['battery'];
            tireHealth = data['tires'];
            oilLevel = data['oilLevel'];
            brakePads = data['brakePads'];
            airFilter = data['airFilter'];
            lastUpdated = data['last_updated'];
          });
        }
      } else if (response.statusCode == 404) {}
    }
  }

  void updateOdometer(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => CarOdometer(
        defaultCarId: widget.defaultCarId,
        userId: widget.userId,
        carHealth: carHealth,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Estimated Car Health',
          style: TextStyle(
            color: Color(0xFFF5F5F5), // White Smoke
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              HealthIndicator(
                label: 'Odometer',
                value: '$odometer km',
                icon: const Icon(
                  MdiIcons.speedometer,
                  size: 40,
                  color: Colors.blue,
                ),
                color: Colors.blue,
                onSubmit: () {
                  updateOdometer(context);
                }, // Electric Blue
              ),
              const SizedBox(width: 20),
              HealthIndicator(
                label: 'Battery',
                value: '$batteryHealth%',
                icon: const Icon(
                  MdiIcons.carBattery,
                  size: 40,
                  color: Colors.blue,
                ),
                color: batteryHealth < 30
                    ? Colors.red
                    : batteryHealth < 60
                        ? Colors.yellow
                        : Colors.green,
                onSubmit: () {}, // Electric Blue
              ),
              const SizedBox(width: 20),
              HealthIndicator(
                label: 'Tires',
                value: '$tireHealth%',
                icon: const Icon(
                  MdiIcons.tire,
                  size: 40,
                  color: Colors.blue,
                ),
                color: tireHealth < 30
                    ? Colors.red
                    : tireHealth < 60
                        ? Colors.yellow
                        : Colors.green,
                onSubmit: () {}, // Electric Blue
              ),
              const SizedBox(width: 20),
              HealthIndicator(
                label: 'Oil Level',
                value: '$oilLevel%',
                icon: const Icon(
                  MdiIcons.engine,
                  size: 40,
                  color: Colors.blue,
                ),
                color: oilLevel < 30
                    ? Colors.red
                    : oilLevel < 60
                        ? Colors.yellow
                        : Colors.green,
                onSubmit: () {}, // Electric Blue
              ),
              const SizedBox(width: 20),
              HealthIndicator(
                label: 'Brake Pads',
                value: '$brakePads%',
                icon: const Icon(
                  MdiIcons.carBrakeWornLinings,
                  size: 40,
                  color: Colors.blue,
                ),
                color: brakePads < 30
                    ? Colors.red
                    : brakePads < 60
                        ? Colors.yellow
                        : Colors.green,
                onSubmit: () {}, // Electric Blue
              ),
              const SizedBox(width: 20),
              HealthIndicator(
                label: 'Air Filter',
                value: '$airFilter%',
                icon: const Icon(
                  MdiIcons.airFilter,
                  size: 40,
                  color: Colors.blue,
                ),
                color: airFilter < 30
                    ? Colors.red
                    : airFilter < 60
                        ? Colors.yellow
                        : Colors.green,
                onSubmit: () {}, // Electric Blue
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class HealthIndicator extends StatelessWidget {
  final String label;
  final String value;
  final Icon icon;
  final Color color;
  final VoidCallback onSubmit;

  const HealthIndicator({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: icon,
          onPressed: onSubmit,
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFF5F5F5),
          ),
        ),
      ],
    );
  }
}

void _showErrorDialog(BuildContext context, String message) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('No Pending Notifications'),
        content: Text(message),
        actions: <Widget>[
          TextButton(
            child: const Text('OK'),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      );
    },
  );
}
