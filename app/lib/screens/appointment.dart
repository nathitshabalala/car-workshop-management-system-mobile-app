import 'dart:convert';
import 'package:app/screens/home.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;

class AppointmentBookingScreen extends StatefulWidget {
  final int serviceId;
  final int userId;

  const AppointmentBookingScreen(
      {super.key, required this.serviceId, required this.userId});

  @override
  _AppointmentBookingScreenState createState() =>
      _AppointmentBookingScreenState();
}

class _AppointmentBookingScreenState extends State<AppointmentBookingScreen> {
  DateTime _selectedDate = DateTime.now();
  String? _selectedTimeSlot;
  List<String> _timeSlots = [];

  @override
  void initState() {
    super.initState();
    _fetchAvailableSlots(_selectedDate);
  }

  Future<void> _fetchAvailableSlots(DateTime date) async {
    String dateStr = DateFormat('yyyy-MM-dd').format(date);
    try {
      final response = await http.get(
        Uri.parse(
            'http://192.168.109.100:8000/api/appointments/available-slots/$dateStr/'),
      );

      if (response.statusCode == 200) {
        List<String> slots =
            List<String>.from(jsonDecode(response.body)['available_slots']);
        if (date.isAtSameMomentAs(DateTime.now())) {
          slots =
              _filterPastTimeSlots(slots); // Filter out past times for today
        }
        setState(() {
          _timeSlots = slots.map((time) => _formatTime(time)).toList();
          _selectedTimeSlot =
              null; // Reset selected time slot when date changes
        });
      } else {
        print('Failed to fetch available slots: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching slots: $e');
    }
  }

  String _formatTime(String time) {
    final DateTime parsedTime = DateFormat('HH:mm:ss').parse(time);
    return DateFormat.jm()
        .format(parsedTime); // Format to 12-hour time with AM/PM
  }

  List<String> _filterPastTimeSlots(List<String> slots) {
    DateTime now = DateTime.now();
    return slots.where((time) {
      DateTime slotTime = DateFormat('HH:mm:ss').parse(time);
      return slotTime.isAfter(
          DateTime(now.year, now.month, now.day, now.hour, now.minute));
    }).toList();
  }

  Future<void> _createAppointment() async {
    if (_selectedTimeSlot == null) {
      _showErrorDialog(context, 'Please select a time slot.');
      return;
    }

    final DateTime parsedTime = DateFormat.jm().parse(_selectedTimeSlot!);
    final String formattedTime = DateFormat('HH:mm:ss').format(parsedTime);

    final appointmentData = {
      'service': widget.serviceId,
      'date': DateFormat('yyyy-MM-dd').format(_selectedDate),
      'time': formattedTime,
    };

    try {
      final response = await http.post(
        Uri.parse('http://192.168.109.100:8000/api/appointments/create/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(appointmentData),
      );

      if (response.statusCode == 201) {

      } else {
        print('Failed to create appointment: ${response.statusCode}');
        _showErrorDialog(
            context, 'Failed to book the appointment. Please try again.');
      }
    } catch (e) {
      print('Error creating appointment: $e');
      _showErrorDialog(context, 'An error occurred. Please try again.');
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
          'Book Appointment',
          style: TextStyle(
            color: Color(0xFFF5F5F5), // White Smoke
            fontWeight: FontWeight.bold,
          ),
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
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            CalendarView(
              selectedDate: _selectedDate,
              onDateSelected: (date) {
                setState(() {
                  _selectedDate = date;
                  _fetchAvailableSlots(
                      date); // Fetch new slots for the selected date
                });
              },
            ),
            const SizedBox(height: 20),
            TimeSlotSelection(
              timeSlots: _timeSlots,
              selectedTimeSlot: _selectedTimeSlot,
              onTimeSlotSelected: (slot) {
                setState(() {
                  _selectedTimeSlot = slot;
                });
              },
            ),
            const SizedBox(height: 20),
            AppointmentSummary(
              selectedDate: _selectedDate,
              selectedTimeSlot: _selectedTimeSlot,
            ),
            const SizedBox(height: 20),
            ConfirmButton(onConfirm: () {
              if (_selectedTimeSlot != null) {
                _createAppointment();
                _showConfirmationDialog(context);
              } else {
                _showErrorDialog(context, 'Please select a time slot.');
              }
            }),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Appointment Confirmed'),
        content: const Text('Your appointment has been successfully booked.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => HomePage(
                          userId: widget.userId,
                        )),
              );
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: const Text('Please select a time slot.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class CalendarView extends StatelessWidget {
  final DateTime selectedDate;
  final Function(DateTime) onDateSelected;

  const CalendarView(
      {super.key, required this.selectedDate, required this.onDateSelected});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Date',
          style: TextStyle(
            color: Color(0xFFF5F5F5), // White Smoke
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1C2B48), // Slightly lighter Midnight Blue
            borderRadius: BorderRadius.circular(10),
          ),
          child: Theme(
            data: ThemeData.light().copyWith(
              primaryColor: const Color(0xFF007AFF), // Electric Blue
              colorScheme: const ColorScheme.light(
                primary: Color(0xFF007AFF), // Electric Blue
                onPrimary: Colors.white, // Text color on selected date
                surface: Color(0xFF1C2B48), // Calendar background
                onSurface: Colors.white, // Text color on calendar dates
              ),
              textTheme: const TextTheme(
                bodyMedium:
                    TextStyle(color: Colors.white), // Calendar text color
              ),
            ),
            child: CalendarDatePicker(
              initialDate: selectedDate,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
              onDateChanged: onDateSelected,
            ),
          ),
        ),
      ],
    );
  }
}

class TimeSlotSelection extends StatelessWidget {
  final List<String> timeSlots;
  final String? selectedTimeSlot;
  final Function(String) onTimeSlotSelected;

  const TimeSlotSelection({
    super.key,
    required this.timeSlots,
    required this.selectedTimeSlot,
    required this.onTimeSlotSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Time Slot',
          style: TextStyle(
            color: Color(0xFFF5F5F5), // White Smoke
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: timeSlots.map((slot) {
            bool isSelected = selectedTimeSlot == slot;
            return ChoiceChip(
              label: Text(slot),
              selected: isSelected,
              onSelected: (selected) {
                onTimeSlotSelected(slot);
              },
              selectedColor: const Color(0xFF007AFF), // Electric Blue
              backgroundColor: const Color(0xFF0A1F44), // Midnight Blue
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFFF5F5F5),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class AppointmentSummary extends StatelessWidget {
  final DateTime selectedDate;
  final String? selectedTimeSlot;

  const AppointmentSummary(
      {super.key, required this.selectedDate, this.selectedTimeSlot});

  @override
  Widget build(BuildContext context) {
    String dateStr = DateFormat('EEEE, MMMM d, yyyy').format(selectedDate);
    String timeStr = selectedTimeSlot ?? 'Not Selected';
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5), // White Smoke
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Appointment Summary',
            style: TextStyle(
              color: Color(0xFF0A1F44), // Midnight Blue
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Date: $dateStr',
            style: const TextStyle(
              color: Color(0xFF0A1F44), // Midnight Blue
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Time: $timeStr',
            style: const TextStyle(
              color: Color(0xFF0A1F44), // Midnight Blue
            ),
          ),
        ],
      ),
    );
  }
}

class ConfirmButton extends StatelessWidget {
  final VoidCallback onConfirm;

  const ConfirmButton({super.key, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green[200],
        foregroundColor: const Color(0xFF007AFF), // Electric Blue
        padding: const EdgeInsets.symmetric(vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      onPressed: onConfirm,
      child: Center(
        child: Text(
          'Confirm Appointment',
          style: TextStyle(
            color: Colors.green[900],
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
