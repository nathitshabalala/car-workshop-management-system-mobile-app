import 'package:app/screens/dashboard.dart';
import 'package:app/screens/profilemanagement.dart';
import 'package:app/screens/servicerequest.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AppointmentManagementScreen extends StatefulWidget {
  final int userId;

  const AppointmentManagementScreen({super.key, required this.userId});

  @override
  _AppointmentManagementScreenState createState() =>
      _AppointmentManagementScreenState();
}

class _AppointmentManagementScreenState
    extends State<AppointmentManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> appointments = [];
  String filterStatus = 'Scheduled';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    fetchAppointments();
  }

  Future<void> fetchAppointments() async {
    final response = await http.get(Uri.parse(
        'http://192.168.109.100:8000/api/appointments/user/${widget.userId}/'));
    if (response.statusCode == 200) {
      setState(() {
        appointments =
            List<Map<String, dynamic>>.from(json.decode(response.body));
      });
    } else {
      throw Exception('Failed to load appointments');
    }
  }

  void _onItemTapped(int index) {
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

  Future<void> updateAppointmentDateTime(
      int id, int service, String date, String time) async {
    final response = await http.patch(
      Uri.parse(
          'http://192.168.109.100:8000/api/appointments/appointments/update/$id/'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, dynamic>{
        'service': service,
        'date': date,
        'time': time,
        'status': 'Scheduled',
      }),
    );
    if (response.statusCode == 200) {
      fetchAppointments();
    } else {
      throw Exception('Failed to update appointment');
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
          'Your Appointments',
          style: TextStyle(
            color: Color(0xFFF5F5F5), // White Smoke
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: const Color(0xFFC0C0C0), // Metallic Silver
          onPressed: () {
            // Navigate back to the previous screen
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            color: const Color(0xFFC0C0C0), // Metallic Silver
            onPressed: () {
              // Show help or information dialog
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF007AFF), // Electric Blue
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'Past'),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                AppointmentListView(
                  appointments: appointments.where((appointment) {
                  final String appointmentStatus = appointment['status'];
                  final bool isMatchingStatus = appointmentStatus == 'Scheduled';
                  return isMatchingStatus;
                }).toList() ,
                  filterStatus: filterStatus,
                  onUpdateDateTime: updateAppointmentDateTime,
                ),
                AppointmentListView(
                  appointments: appointments.where((appointment) {
                  final String appointmentStatus = appointment['status'];
                  final bool isMatchingStatus = appointmentStatus == 'Completed';
                  return isMatchingStatus;
                  }).toList() ,
                filterStatus: filterStatus,
                  onUpdateDateTime: updateAppointmentDateTime,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AppointmentListView extends StatelessWidget {
  final List<Map<String, dynamic>> appointments;
  final String filterStatus;
  final Function(int, int, String, String) onUpdateDateTime;

  const AppointmentListView({
    super.key,
    required this.appointments,
    required this.filterStatus,
    required this.onUpdateDateTime,
  });

  @override
  Widget build(BuildContext context) {
    final filteredAppointments = appointments;

    return ListView.builder(
      itemCount: filteredAppointments.length,
      itemBuilder: (context, index) {
        final appointment = filteredAppointments[index];
        return AppointmentCard(
          appointment: appointment,
          onUpdateDateTime: onUpdateDateTime,
        );
      },
    );
  }
}

class AppointmentCard extends StatelessWidget {
  final Map<String, dynamic> appointment;
  final Function(int, int, String, String) onUpdateDateTime;

  const AppointmentCard({
    super.key,
    required this.appointment,
    required this.onUpdateDateTime,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFFF5F5F5), // White Smoke
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Date: ${appointment['date']}',
              style: const TextStyle(
                color: Color(0xFF0A1F44), // Midnight Blue
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Time: ${appointment['time']}',
              style: const TextStyle(
                color: Color(0xFF0A1F44), // Midnight Blue
              ),
            ),
            Text(
              'Service: ${appointment['service_details']['service_type']['name']}',
              style: const TextStyle(
                color: Color(0xFF0A1F44), // Midnight Blue
              ),
            ),
            Text(
              'Car: ${appointment['service_details']['car']['predefined_car']['make']} ${appointment['service_details']['car']['predefined_car']['model']}',
              style: const TextStyle(
                color: Color(0xFF0A1F44), // Midnight Blue
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2025),
    );
    if (picked != null) {
      return "${picked.year}-${picked.month}-${picked.day}";
    }
    return null;
  }

  Future<String?> selectTime(BuildContext context) async {
    final TimeOfDay? picked =
        await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) {
      return "${picked.hour}:${picked.minute}";
    }
    return null;
  }
}
