import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../screens/quoteapproval.dart';
import 'package:http/http.dart' as http;

import 'recomended_service.dart';

class ServiceTile extends StatefulWidget {
  final int userId;
  final RecommendedService? selectedService;

  const ServiceTile(
      {super.key, required this.userId, required this.selectedService});

  @override
  _ServiceTileState createState() => _ServiceTileState();
}

class _ServiceTileState extends State<ServiceTile> {
  bool _isExpanded = false;

  Map<String, dynamic>? _defaultCar;
  @override
  void initState() {
    super.initState();
    fetchDefaultCar();
  }

  Future<void> fetchDefaultCar() async {
    try {
      final response = await http.get(Uri.parse(
          'http://192.168.109.100:8000/api/cars/user/${widget.userId}/default_car/'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _defaultCar = data;
        });
      } else {
        print('Failed to load default car: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching default car: $e');
    }
  }

  Future<void> submitRequest() async {
    if (_defaultCar == null) {
      _showErrorDialog(context, 'Please add a car first.');
      return;
    }

    final requestBody = {
      "car": _defaultCar!['id'],
      "service_type": widget.selectedService!.id,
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
      print(e);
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

//Selected Service
  void _onServiceTapped() {
    submitRequest();
  }

  @override
  Widget build(BuildContext context) {
    // return ListTile(
    //   leading: const Icon(Icons.chevron_right,
    //       color: Color(0xFF007AFF)), // Electric Blue
    //   title: Text(
    //     widget.serviceName,
    //     style: const TextStyle(
    //       color: Color(0xFFB0B0B0), // Silver Grey
    //     ),
    //   ),
    //   subtitle: Text(
    //     widget.date,
    //     style: const TextStyle(
    //       color: Color(0xFFB0B0B0), // Silver Grey
    //     ),
    //   ),

    //   onTap: () {
    //     _onServiceTapped(widget.serviceId);
    //   },
    // );

    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Column(
        children: [
          ListTile(
            title: Text(
              widget.selectedService!.name,
              style: const TextStyle(color: Colors.black), // Silver Grey),
            ), // Silver Grey),
            subtitle: Text('Due Date: ${widget.selectedService!.dueDate}'),
            trailing: IconButton(
              icon: Icon(_isExpanded ? Icons.expand_less : Icons.expand_more),
              onPressed: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
            ),
          ),
          if (_isExpanded == true)
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailRow(Icons.schedule, 'Service Frequency:',
                      'Every ${widget.selectedService!.frequency} km '),
                  _buildDetailRow(Icons.money, 'labour Cost:',
                      '\R${widget.selectedService!.labourCost} '),
                  _buildDetailRow(Icons.history, 'Last Service:',
                      widget.selectedService!.lastService),
                  _buildDetailRow(
                      Icons.calendar_today,
                      'Suggested Appointment:',
                      widget.selectedService!.suggestedAppointment),
                  const SizedBox(height: 8.0),
                  Center(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[100],
                        foregroundColor: const Color(0xFF151C24),
                        padding: const EdgeInsets.symmetric(
                            vertical: 15, horizontal: 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        _onServiceTapped();
                      },
                      icon: const Icon(Icons.book_online),
                      label: const Text('Book Service'),
                    ),
                  ),
                ],
              ),
            ),
        ],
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

Widget _buildDetailRow(IconData icon, String title, String detail) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(
      children: [
        Icon(icon, color: Colors.blueGrey),
        const SizedBox(width: 8.0),
        Text(
          '$title ',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Expanded(
          child: Text(detail),
        ),
      ],
    ),
  );
}
