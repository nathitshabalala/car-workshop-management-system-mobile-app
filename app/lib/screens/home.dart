// ignore_for_file: empty_catches

import 'package:app/screens/servicerequest.dart';
import 'package:flutter/material.dart';
import 'appointmentmanagement.dart';
import 'authentication.dart';
import 'dashboard.dart';
import 'invoicemanagement.dart';
import 'profilemanagement.dart';

class HomePage extends StatefulWidget {
  final int userId;
  const HomePage({super.key, required this.userId});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void logout(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const AuthenticationScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> widgetOptions = <Widget>[
      CarDashboard(userId: widget.userId),
      ServiceRequestScreen(userId: widget.userId, selectedService: null,),
      AppointmentManagementScreen(userId: widget.userId,),
      InvoiceManagementScreen(userId: widget.userId),
      ProfileManagementScreen(userId: widget.userId,)
    ];

    return MaterialApp(
       home: Scaffold(
      //   appBar: AppBar(
      //     foregroundColor: Colors.red[900],
      //     backgroundColor:  const Color(0xFF0A1F44),
      //   ),
        
        body: widgetOptions.elementAt(_selectedIndex),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.build),
              label: 'Services',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.schedule_outlined),
              label: 'Appointment',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long),
              label: 'Invoices',
            ),
            BottomNavigationBarItem(
            icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
          currentIndex: _selectedIndex,
          selectedItemColor: Colors.blue,
          unselectedItemColor: Colors.red[900],
          backgroundColor: Colors.white,
          onTap: _onItemTapped,
        ),
      ),
    );
  }
}
