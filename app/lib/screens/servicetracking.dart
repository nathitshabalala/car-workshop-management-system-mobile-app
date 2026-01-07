import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'home.dart';
import 'serviceReport.dart';

class ServiceTrackingScreen extends StatefulWidget {
  final int serviceId;
  final int userId;
  final int carId;

  const ServiceTrackingScreen(
      {super.key, required this.serviceId, required this.userId, required this.carId});

  @override
  _ServiceTrackingScreenState createState() => _ServiceTrackingScreenState();
}

class _ServiceTrackingScreenState extends State<ServiceTrackingScreen> {
  List<Map<String, dynamic>> tasks = [];
  late Timer _updateTimer;
  List<Step> _steps = [];
  Map<String, dynamic> serviceReport = {};

  @override
  void initState() {
    super.initState();
    _fetchTasks();
    _updateTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      _fetchTasks();
      setSteps();
    });
  }

  @override
  void dispose() {
    _updateTimer.cancel();
    super.dispose();
  }

  Future<void> _fetchTasks() async {
    final response = await http.get(
      Uri.parse(
          'http://192.168.109.100:8000/api/tasks/service/${widget.serviceId}/'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> taskData = jsonDecode(response.body);
      setState(() {
        tasks = taskData.map((task) {
          return {
            'name': task['description'],
            'isCompleted': task['status'].toLowerCase() == 'completed',
            'details': task['description'],
            'status': task['status'],
            'service': task['service']['service_type']['name'],
            'car': task['service']['car']['predefined_car']['make'],
            'reg_no': task['service']['car']['reg_no'],
            'mechanic': task['assigned_to']['user']['name'] +
                ' ' +
                task['assigned_to']['user']['surname'],
            'date': task['service']['date'],
          };
        }).toList();
      });
    } else {
      print('Failed to load tasks: ${response.statusCode}');
      setState(() {
      });
    }
  }

  int _currentStep = 0;

  Future<void> setSteps() async {
    int currentStep = 0;
    if (tasks.isNotEmpty) {
      List<Step> newSteps = [];
      for (int i = 0; i <=tasks.length - 1; i++) {
        newSteps.add(Step(
          title: Text(
            tasks[i]['name']!,
            style: const TextStyle(color: Colors.white),
          ),
          content: Text(
            tasks[i]['details']!,
            style: TextStyle(color: Colors.green[200]),
          ),
          isActive: (tasks[i]['status'] == 'Pending')
              ? false
              : (true && (currentStep = currentStep + 1) == currentStep),
          state: ((tasks[i]['status'] == 'Pending') ? false : true)
              ? StepState.complete
              : StepState.indexed,
        ));
      }
      if (currentStep == tasks.length) {
        currentStep--;
      }
      setState(() {
        _steps = newSteps;
        _currentStep = currentStep;
      });
    } else {
      print("No Tasks");
    }
  }

  //Update Health when Service is done
  Future<void> getCarHealth() async {
    try {
      final response = await http.get(
        Uri.parse(
            'http://192.168.109.100:8000/api/carhealth/${widget.carId}/carhealth/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        
        final responseData = jsonDecode(response.body);
        //Updating Car Health
        updateCarHealth(responseData);
      }
    } catch (e) {
      print('$e An error occurred. Please try again.');
    }
  }


  Future<void> updateCarHealth(responseData) async {
            int battery = responseData[0]['battery'];
            int tires=  responseData[0]['tires'];
            int oilLevel=  responseData[0]['oilLevel'];
            int brakePads=  responseData[0]['brakePads'];
            int airFilter=  responseData[0]['airFilter'];

            switch (tasks[1]['service']) {
              case "Battery Replacement":
                battery = 100;
                break;
                case "Wheel Service":
                tires = 100;
                break;
                case "Oil Change":
                oilLevel = 100;
                break;
                case "Brake Service":
                brakePads = 100;
                break;
                case "Air Conditioning Service":
                airFilter = 100;
                break;
              default:
            }

    final url = Uri.parse('http://192.168.109.100:8000/api/carhealth/edit/${responseData[0]['id'].toString()}/');
    try {
      final response = await http.patch(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(
          {
            "car": widget.carId,
            "odometer": responseData[0]['odometer'],
            "battery": battery,
            "tires": tires,
            "oilLevel": oilLevel,
            "brakePads": brakePads,
            "airFilter": airFilter,
            "last_updated": DateTime.now().toString()
        }),
      );
      if (response.statusCode == 200) {
        print('Car Health updated');
      } else {
        throw Exception('Failed to update task status');
      }
    } catch (error) {
      print('Error car health status: $error');
    }
  }

  //Fetch Service Report
  Future<void> getServiceReport(int serviceId) async {
    try {
      final response = await http.get(
        Uri.parse(
            'http://192.168.109.100:8000/api/servicereport/service-reports/by-service/$serviceId/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        setState(() {
          getCarHealth();
          serviceReport = responseData[0];
        });
      }
    } catch (e) {
      print('$e An error occurred. Please try again.');
    }
  }

  Future<Uint8List> _downloadImage(String imageUrl) async {
    final response = await http.get(Uri.parse(imageUrl));
    if (response.statusCode == 200) {
      return response.bodyBytes;
    } else {
      throw Exception('Failed to load image');
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFF0A1F44), // Midnight Blue
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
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
        title: const Text(
          'Track Service progress',
          style: TextStyle(
              color: Color(0xFFF5F5F5), // White Smoke
              fontWeight: FontWeight.bold,
              fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            color: Colors.yellow,
            onPressed: () {
              // Show help or information dialog
            },
          ),
        ],
      ),
      body: _steps.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                SizedBox(
                  width: 325,
                  child: Card(
                    margin: const EdgeInsets.all(2.0),
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Service: ${tasks[1]['service']}',
                            style: const TextStyle(
                                color: Color(0xFF0A1F44)), // Midnight Blue
                          ),
                          Text(
                            'Car: ${tasks[1]['car']}',
                            style: const TextStyle(
                                color: Color(0xFF0A1F44)), // Midnight Blue
                          ),
                          Text(
                            'Registration: ${tasks[1]['reg_no']}',
                            style: const TextStyle(
                                color: Color(0xFF0A1F44)), // Midnight Blue
                          ),
                          Text(
                            'Assigned to: ${tasks[1]['mechanic']}',
                            style: const TextStyle(
                                color: Color(0xFF0A1F44)), // Midnight Blue
                          ),
                          Text(
                            'Date: ${tasks[1]['date']}',
                            style: const TextStyle(
                                color: Color(0xFF0A1F44)), // Midnight Blue
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Stepper(
                    key: UniqueKey(),
                    currentStep: _currentStep,
                    controlsBuilder:
                        (BuildContext context, ControlsDetails details) {
                      return const SizedBox.shrink();
                    },
                    steps: _steps,
                    onStepTapped: null,
                  ),
                ),
                Card(
                          margin: const EdgeInsets.all(16.0),
                          color: Colors.red[900],
                          child: Padding(
                            padding: const EdgeInsets.all(2.0),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green[200],
                                shadowColor: Colors.amber,
                                foregroundColor:
                                    const Color(0xFF007AFF), // Electric Blue
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 40, vertical: 15),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () async {
                                getServiceReport(widget.serviceId);
                                ServiceReportPdfGenerator(
                                        serviceReport: serviceReport)
                                    .generatePdf();
                              },
                              child: const Text(
                                'View Service Report',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                if (_steps.isNotEmpty && _currentStep + 1 == _steps.length)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.directions_car,
                          size: 60,
                          color: Colors.green,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Your car is Ready for collection!',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Georgia',
                            fontStyle: FontStyle.italic,
                            color: Colors.green,
                            shadows: [
                              Shadow(
                                blurRadius: 5.0,
                                color: Colors.black.withOpacity(0.5),
                                offset: const Offset(2.0, 2.0),
                              ),
                            ],
                          ),
                        ),
                        
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
