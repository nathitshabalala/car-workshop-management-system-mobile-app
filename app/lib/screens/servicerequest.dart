import 'dart:convert';
import 'package:app/models/service_type.dart';
import 'package:app/screens/appointmentmanagement.dart';
import 'package:app/screens/dashboard.dart';
import 'package:app/screens/profilemanagement.dart';
import 'package:app/screens/quoteapproval.dart';
import 'package:app/widgets/service/car_selection.dart';
import 'package:app/widgets/service/service_selection.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import 'home.dart';

class ServiceRequestScreen extends StatefulWidget {
  final int userId;
  final ServiceType? selectedService;
  const ServiceRequestScreen(
      {super.key, required this.userId, this.selectedService});

  @override
  _ServiceRequestScreenState createState() => _ServiceRequestScreenState();
}

class _ServiceRequestScreenState extends State<ServiceRequestScreen> {
  ServiceType? _selectedService;
  List<ServiceType> _serviceTypes = [];
  List<dynamic> _userCars = [];
  bool _isLoading = true;
  Map<String, dynamic>? _selectedCar;

  @override
  void initState() {
    super.initState();
    _selectedService =
        widget.selectedService; //if navigating from recommended Service
    fetchServiceTypes();
    fetchUserCars();
  }

  void _onItemTapped(int index) {
    setState(() {
    });

    switch (index) {
      case 0:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CarDashboard(userId: widget.userId),
          ),
        );
        break;
      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ServiceRequestScreen(userId: widget.userId),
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
    try {
      final response = await http.get(Uri.parse(
          'http://192.168.109.100:8000/api/cars/user/${widget.userId}/default_car/'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _selectedCar = data;
        });
      } else {
        print('Failed to load default car: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching default car: $e');
    }
  }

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

  Future<void> fetchUserCars() async {
    try {
      final response = await http.get(Uri.parse(
          'http://192.168.109.100:8000/api/cars/users/${widget.userId}/cars/'));

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _userCars = data;
        });
      } else {
        print('Failed to load user cars: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching user cars: $e');
    }
  }

  Future<void> submitRequest() async {
    if (_selectedCar == null) {
      _showErrorDialog(context, 'Please select a car.');
      return;
    }

    if (_selectedService == null) {
      _showErrorDialog(context, 'Please select a service.');
      return;
    }

    final requestBody = {
      "car": _selectedCar!['id'],
      "service_type": _selectedService!.id,
      "date": DateFormat('yyyy-MM-dd').format(DateTime.now())
    };

    print(jsonEncode(requestBody));

    try {
      final response = await http.post(
        Uri.parse('http://192.168.109.100:8000/api/services/add/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        final serviceId = responseData['service']['id'];
        //Creating a Service Report when a service request is created
        print('Received service ID: $serviceId');
        createServiceReport(serviceId);

        if (serviceId == null) {
          _showErrorDialog(context, 'Service ID is null.');
          return;
        }

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => QuoteApprovalScreen(
                userId: widget.userId, serviceId: serviceId),
          ),
        );
      } else {
        _showErrorDialog(
            context, 'Failed to submit request. Please try again.');
      }
    } catch (e) {
      _showErrorDialog(context, 'An error occurred. Please try again.');
    }
  }

  //Create Service Report for Each Service Request That is Created
  Future<void> createServiceReport(int serviceId) async {
      final requestBody = {
      "service": serviceId,
      "task_reports": [],
      "last_updated": DateTime.now().toString()
    };

    try {
      final response = await http.post(
        Uri.parse('http://192.168.109.100:8000/api/servicereport/service-reports/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 201) {
        jsonDecode(response.body);

      } else {
        _showErrorDialog(
            context, 'Failed to create service report. Please try again.');
      }
    } catch (e) {
      _showErrorDialog(context, ' An error occurred. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1F44), // Midnight Blue
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Service Request',
          style: TextStyle(
            color: Color(0xFFF5F5F5), // White Smoke
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: Colors.red[900], // Metallic Silver
          onPressed: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => HomePage(
                        userId: widget.userId,
                      )),
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            color: Colors.yellow,
            onPressed: () {
              // Show help dialog or page
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                children: [
                  CarSelection(
                    userCars: _userCars,
                    onCarSelected: (car) {
                      setState(() {
                        _selectedCar = car;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  ServiceTypeSelection(
                    serviceTypes: _serviceTypes,
                    selectedService: _selectedService,
                    onServiceSelected: (service) {
                      setState(() {
                        _selectedService = service;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  SummaryAndSubmitSection(
                    selectedCar: _selectedCar,
                    selectedService: _selectedService,
                    onSubmit: submitRequest,
                  ),
                ],
              ),
      ),
    );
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
}

class SummaryAndSubmitSection extends StatelessWidget {
  final Map<String, dynamic>? selectedCar;
  final ServiceType? selectedService;
  final VoidCallback onSubmit;

  const SummaryAndSubmitSection({
    super.key,
    required this.selectedCar,
    required this.selectedService,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Summary',
          style: TextStyle(
            color: Color(0xFFF5F5F5),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        if (selectedCar != null)
          Text(
            'Selected Car: ${selectedCar!['predefined_car']['make']} ${selectedCar!['predefined_car']['model']} ${selectedCar!['predefined_car']['year']}',
            style: const TextStyle(color: Color(0xFFB0B0B0)),
          ),
        if (selectedService != null)
          Text(
            'Selected Service: ${selectedService!.name}',
            style: const TextStyle(color: Color(0xFFB0B0B0)),
          ),
        if (selectedService != null)
          Text(
            'Estimated Labor Cost: R${selectedService!.labourCost.toStringAsFixed(2)}',
            style: const TextStyle(color: Color(0xFFB0B0B0)),
          ),
        const SizedBox(height: 20),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green[100],
            foregroundColor: const Color(0xFF151C24),
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: onSubmit,
          child: const Center(
            child: Text(
              'Submit Request',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
