import 'package:app/models/quote.dart';
import 'package:app/screens/appointment.dart';
import 'package:app/screens/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'home.dart';

class QuoteApprovalScreen extends StatefulWidget {
  final int serviceId;
  final int userId;

  const QuoteApprovalScreen(
      {super.key, required this.serviceId, required this.userId});

  @override
  _QuoteApprovalScreenState createState() => _QuoteApprovalScreenState();
}

class _QuoteApprovalScreenState extends State<QuoteApprovalScreen> {
  late Future<List<Quote>> futureQuotes;

  @override
  void initState() {
    super.initState();
    futureQuotes = fetchQuotes(widget.serviceId);
  }

  Future<void> submitQuote(int quoteId, String status) async {
    final requestBody = {"status": status};

    try {
      final response = await http.patch(
        Uri.parse(
            'http://192.168.109.100:8000/api/quotes/change_status/$quoteId/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => status == "Accepted"
                ? AppointmentBookingScreen(
                    serviceId: widget.serviceId, userId: widget.userId)
                : CarDashboard(userId: widget.userId),
          ),
        );
      } else {
        print(response.body);
        throw Exception('Failed to submit quote');
      }
    } catch (e) {
      print(e);
    }
  }

  Future<List<Quote>> fetchQuotes(int serviceId) async {
    final response = await http.get(
        Uri.parse('http://192.168.109.100:8000/api/quotes/service/$serviceId/'));

    if (response.statusCode == 200) {
      List<dynamic> body = json.decode(response.body);
      
      
      return body.map((dynamic item) => Quote.fromJson(item)).toList();
      
    } else {
      throw Exception('Failed to load quotes');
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
          'Service Quote',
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
            icon: const Icon(Icons.info_outline),
            color: Colors.yellow, // Metallic Silver
            onPressed: () {
              // Show additional information or help
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Quote>>(
        future: futureQuotes,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            print(' ---------------- ${snapshot.error}----------------');

            return const Center(child: Text('Failed to load quotes'));
          } else {
            List<Quote> quotes = snapshot.data!;
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView(
                children: [
                  ...quotes.map((quote) => QuoteDetailsSection(quote: quote)),
                  const SizedBox(height: 20),
                  CostBreakdownSection(quotes: quotes),
                  const SizedBox(height: 20),
                  ApprovalActionsSection(
                    quoteId: quotes.first.id,
                    submitQuote: submitQuote,
                    userId: widget.userId,
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}

class QuoteDetailsSection extends StatelessWidget {
  final Quote quote;

  const QuoteDetailsSection({super.key, required this.quote});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Service Summary',
          style: TextStyle(
            color: Color(0xFFF5F5F5), // White Smoke
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Card(
          color: const Color(0xFFF5F5F5), // White Smoke
          child: ListTile(
            leading: Icon(
              Icons.build,
              color: Colors.yellow[900],
            ),
            title: Text(
              quote.service.serviceType.name,
              style: const TextStyle(
                color: Color(0xFF0A1F44), // Midnight Blue
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              quote.service.serviceType.description,
              style: const TextStyle(
                color: Color(0xFF0A1F44), // Midnight Blue
              ),
            ),
            trailing: Text(
              'R${double.parse(quote.totalPrice) + double.parse(quote.tax) + double.parse(quote.laborFees)}',
              style: const TextStyle(
                color: Color(0xFF0A1F44), // Midnight Blue
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class CostBreakdownSection extends StatelessWidget {
  final List<Quote> quotes;

  const CostBreakdownSection({super.key, required this.quotes});

  @override
  Widget build(BuildContext context) {
    double totalCost =
        quotes.map((q) => double.parse(q.totalPrice)).reduce((a, b) => a + b);
    double taxAmount =
        quotes.map((q) => double.parse(q.tax)).reduce((a, b) => a + b);
    double labourFees =
        quotes.map((q) => double.parse(q.laborFees)).reduce((a, b) => a + b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Cost Breakdown',
          style: TextStyle(
            color: Color(0xFFF5F5F5), // White Smoke
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        ...quotes.expand((quote) => quote.parts).map((part) {
          return ListTile(
            title: Text(
              part.predefinedPart.name,
              style: const TextStyle(
                color: Color(0xFFB0B0B0), // Silver Grey
              ),
            ),
            subtitle: Text(
              part.predefinedPart.description,
              style: const TextStyle(
                color: Color(0xFFB0B0B0), // Silver Grey
              ),
            ),
            trailing: Text(
              'R${part.price}',
              style: const TextStyle(
                color: Color(0xFFB0B0B0), // Silver Grey
              ),
            ),
          );
        }),
        const Divider(color: Color(0xFFB0B0B0)),
        ListTile(
          title: const Text(
            'Labour',
            style: TextStyle(
              color: Color(0xFFF5F5F5), // White Smoke
            ),
          ),
          trailing: Text(
            'R${labourFees.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Color(0xFF007AFF), // Electric Blue
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ListTile(
          title: const Text(
            'Tax',
            style: TextStyle(
              color: Color(0xFFF5F5F5), // White Smoke
            ),
          ),
          trailing: Text(
            'R${taxAmount.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Color(0xFF007AFF), // Electric Blue
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ListTile(
          title: const Text(
            'Total',
            style: TextStyle(
              color: Color(0xFFF5F5F5), // White Smoke
              fontWeight: FontWeight.bold,
            ),
          ),
          trailing: Text(
            'R${(totalCost + taxAmount + labourFees).toStringAsFixed(2)}',
            style: const TextStyle(
              color: Color(0xFF007AFF), // Electric Blue
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class NotesSection extends StatelessWidget {
  const NotesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Additional Notes',
          style: TextStyle(
            color: Color(0xFFF5F5F5), // White Smoke
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          maxLines: 3,
          style: const TextStyle(color: Color(0xFFF5F5F5)), // White Smoke
          decoration: InputDecoration(
            hintText: 'Enter any additional notes or comments...',
            hintStyle: const TextStyle(color: Color(0xFFB0B0B0)), // Silver Grey
            filled: true,
            fillColor: const Color(0xFF0A1F44), // Midnight Blue
            border: OutlineInputBorder(
              borderSide: const BorderSide(
                color: Color(0xFFB0B0B0), // Silver Grey
              ),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }
}

class ApprovalActionsSection extends StatelessWidget {
  final int quoteId;
  final int userId;
  final Future<void> Function(int quoteId, String status) submitQuote;

  const ApprovalActionsSection({
    super.key,
    required this.quoteId,
    required this.submitQuote,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green[200],
            foregroundColor: const Color(0xFF007AFF), // Electric Blue
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () async {
            final confirmed = await _showConfirmationDialog(
              context,
              'Approve Quote',
              'Are you sure you want to approve this quote?',
            );
            if (confirmed) {
              await submitQuote(quoteId, 'Accepted');
              // Navigate or refresh as needed
            }
          },
          child: const Text(
            'Accept',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red[200],
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () async {
            final confirmed = await _showConfirmationDialog(
              context,
              'Decline Quote',
              'Are you sure you want to decline this quote?',
            );
            if (confirmed) {
              await submitQuote(quoteId, 'Declined');
              Navigator.of(context).pop();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => HomePage(
                          userId: userId,
                        )),
              );
            }
          },
          child: const Text(
            'Decline',
            style: TextStyle(
              color: Color(0xFF1C1C1C), // Dark text
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Future<bool> _showConfirmationDialog(
      BuildContext context, String title, String content) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(true);
            },
            child: const Text('Yes'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(false);
            },
            child: const Text('No'),
          ),
        ],
      ),
    ).then((result) => result ?? false); // Handle null case
  }
}
