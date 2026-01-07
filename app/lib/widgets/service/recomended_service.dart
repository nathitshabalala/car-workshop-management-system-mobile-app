import 'package:app/models/CarHealth.dart';
import 'package:app/widgets/service/service_tile.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:app/models/service_type.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class RecommendedServicesSection extends StatefulWidget {
  final int userId;
  final int defaultCarId;
  final CarHealth carHealth;
  const RecommendedServicesSection({
    super.key,
    required this.userId,
    required this.carHealth,
    required this.defaultCarId,
  });

  @override
  _RecommendedServicesSectionState createState() =>
      _RecommendedServicesSectionState();
}

class _RecommendedServicesSectionState
    extends State<RecommendedServicesSection> {
  int _defaultCarId = 0;
  List<ServiceType> _serviceTypes = [];
  late List<RecommendedService> _recommendedServices = [];
  bool _isLoading = true;

  int carHealthId = 0;
  int odometer = 0;
  int batteryHealth = 0;
  int tireHealth = 0;
  int oilLevel = 0;
  int brakePads = 0;
  int airFilter = 0;
  String lastUpdated = "-";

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
      } else {
        setState(() {
          _defaultCarId = data['id'];
          fetchCarHealth(_defaultCarId);
        });
      }
    } else if (response.statusCode == 404) {}
  }

//Fetch Car Health
  Future<void> fetchCarHealth(int defaultCarId) async {
    print('No data available ---------$defaultCarId');

    try {
      final response = await http.get(
        Uri.parse(
            'http://192.168.109.100:8000/api/carhealth/$defaultCarId/carhealth/'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        if (jsonData.isEmpty) {
          print('No data available.');
        } else if (mounted) {
          final data = jsonData[0];

          setState(() {
            carHealthId = data['id'];
            odometer = data['odometer'];
            batteryHealth = data['battery'];
            tireHealth = data['tires'];
            oilLevel = data['oilLevel'];
            brakePads = data['brakePads'];
            airFilter = data['airFilter'];
            lastUpdated = data['last_updated'];

            recommendServices(
                batteryHealth, tireHealth, oilLevel, brakePads, airFilter);
          });
        }
      } else if (response.statusCode == 404) {
        print('Car health data not found for the given ID.');
      } else {
        print('Failed to fetch data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching car health data: $e');
    }
  }

//Fetching all Services
  Future<void> fetchServiceTypes() async {
    try {
      final response = await http
          .get(Uri.parse('http://192.168.109.100:8000/api/service_types/'));

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _serviceTypes =
              data.map((json) => ServiceType.fromJson(json)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
        _showErrorDialog(
            context, 'Failed to load service types. Please try again.');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorDialog(context,
          'An error occurred while loading service types. Please check your connection and try again.');
    }
  }

  Future<String> getLastServiceDate(String serviceName) async {
    String lastServiceDate = "----";
    print(serviceName);

    try {
      final response = await http.get(Uri.parse(
          'http://192.168.109.100:8000/api/services/user/${widget.userId}/latest_service/'));

      if (response.statusCode == 200) {
        Map<String, dynamic> data = jsonDecode(response.body);
        List<dynamic> latestServicesJson = data['latest_services'];

        List<Service> latestServices = latestServicesJson.map((json) {
          return Service.fromJson(json); // Directly convert to Service
        }).toList();

        // Find the latest date for the specified service type
        List<String> dates = latestServices
            .where((service) => service.serviceType == serviceName)
            .map((service) => service.date)
            .toList();

        if (dates.isNotEmpty) {
          lastServiceDate = dates.reduce((a, b) => a.compareTo(b) > 0 ? a : b);
        } else {
          lastServiceDate =
              "-"; // Handle case where there are no matching services
        }
      } else {
        // Handle other response statuses
        print('Error: ${response.statusCode}');
      }
    } catch (e) {
      // Handle exceptions
      print('Exception: $e');
    }

    return lastServiceDate;
  }

  //Service Recommendation [top 3 services]
  Future<void> recommendServices(int batteryHealth, int tireHealth,
      int oilLevel, int brakePads, int airFilter) async {
    List<int> carHealthList = [
      batteryHealth,
      tireHealth,
      oilLevel,
      brakePads,
      airFilter
    ];

    List<ServiceType> services = _serviceTypes;
    List<RecommendedService> recommendedServices = _recommendedServices;

    // 1. Pair each health value with its corresponding service index
    List<Map<String, dynamic>> healthWithIndex = [];
    for (int i = 0; i < carHealthList.length; i++) {
      healthWithIndex.add({'index': i, 'health': carHealthList[i]});
    }

    // 2. Sort the list based on health values
    healthWithIndex.sort((a, b) => a['health'].compareTo(b['health']));

    // 3. Get the top 3 services with the lowest health values
    for (int i = 0; i < 3 && i < healthWithIndex.length; i++) {
      int index = healthWithIndex[i]['index'];
      print(
          "Lowest health: ${carHealthList[index]} for service: ${services[index].name}");

      switch (services[index].name) {
        case "Battery Replacement":

          //Battery Replacement Service

          RecommendedService service = new RecommendedService(
              id: services[3].id,
              name: services[3].name,
              dueDate: DateFormat('yyyy-MM-dd').format(DateTime.now()),
              frequency: 60000,
              lastService: await getLastServiceDate(services[3].name),
              labourCost: services[3].labourCost,
              suggestedAppointment:
                  DateFormat('yyyy-MM-dd').format(DateTime.now()));

          recommendedServices.add(service);

          break;
        case "Wheel Service":
          RecommendedService service = new RecommendedService(
              id: services[6].id,
              name: services[6].name,
              dueDate: DateFormat('yyyy-MM-dd').format(DateTime.now()),
              frequency: 60000,
              lastService: await getLastServiceDate(services[6].name),
              labourCost: services[6].labourCost,
              suggestedAppointment:
                  DateFormat('yyyy-MM-dd').format(DateTime.now()));

          recommendedServices.add(service);

          break;
        case "Health Check":
          RecommendedService service = new RecommendedService(
              id: services[1].id,
              name: services[1].name,
              dueDate: DateFormat('yyyy-MM-dd').format(DateTime.now()),
              frequency: 15000,
              lastService: await getLastServiceDate(services[1].name),
              labourCost: services[1].labourCost,
              suggestedAppointment:
                  DateFormat('yyyy-MM-dd').format(DateTime.now()));

          recommendedServices.add(service);

          break;
        case "Brake Service":
          RecommendedService service = new RecommendedService(
              id: services[5].id,
              name: services[5].name,
              dueDate: DateFormat('yyyy-MM-dd').format(DateTime.now()),
              frequency: 70000,
              lastService: await getLastServiceDate(services[5].name),
              labourCost: services[5].labourCost,
              suggestedAppointment:
                  DateFormat('yyyy-MM-dd').format(DateTime.now()));

          recommendedServices.add(service);
          break;
        case "Air Conditioning Service":
          RecommendedService service = new RecommendedService(
              id: services[4].id,
              name: services[4].name,
              dueDate: DateFormat('yyyy-MM-dd').format(DateTime.now()),
              frequency: 20000,
              lastService: await getLastServiceDate(services[4].name),
              labourCost: services[4].labourCost,
              suggestedAppointment:
                  DateFormat('yyyy-MM-dd').format(DateTime.now()));

          recommendedServices.add(service);
          break;

        case "Oil Change":
          RecommendedService service = new RecommendedService(
              id: services[6].id,
              name: services[6].name,
              dueDate: DateFormat('yyyy-MM-dd').format(DateTime.now()),
              frequency: 60000,
              lastService: await getLastServiceDate(services[6].name),
              labourCost: services[6].labourCost,
              suggestedAppointment:
                  DateFormat('yyyy-MM-dd').format(DateTime.now()));

          recommendedServices.add(service);

          break;

        default:
          RecommendedService service = new RecommendedService(
              id: services[3].id,
              name: services[3].name,
              dueDate: DateFormat('yyyy-MM-dd').format(DateTime.now()),
              frequency: 60000,
              lastService: "-",
              labourCost: services[3].labourCost,
              suggestedAppointment:
                  DateFormat('yyyy-MM-dd').format(DateTime.now()));

          recommendedServices.add(service);
      }

      setState(() {
        _recommendedServices = recommendedServices;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchDefaultCar();
    fetchServiceTypes();
  }

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Error'),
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

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recommended Services',
          style: TextStyle(
            color: Color(0xFFF5F5F5), // White Smoke
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(
          height: 400.0,
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: _recommendedServices.length,
                  itemBuilder: (context, index) {
                    final service = _recommendedServices[index];
                    return ServiceTile(
                      userId: widget.userId,
                      selectedService: service,
                    );
                  }),
        ),
      ],
    );
  }
}

class RecommendedService {
  final int id;
  final String name;
  final String dueDate;
  final int frequency;
  final String lastService;
  final double labourCost;
  final String suggestedAppointment;

  RecommendedService(
      {required this.id,
      required this.name,
      required this.dueDate,
      required this.frequency,
      required this.lastService,
      required this.labourCost,
      required this.suggestedAppointment});
}

class Service {
  late final int id;
  late final int car;
  late final String serviceType;
  late final String status;
  late final String date;

  Service({
    required this.id,
    required this.car,
    required this.serviceType,
    required this.status,
    required this.date,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'],
      car: json['car'],
      serviceType: json['service_type'],
      status: json['status'],
      date: json['date'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'car': car,
      'service_type': serviceType,
      'status': status,
      'date': date,
    };
  }
}
