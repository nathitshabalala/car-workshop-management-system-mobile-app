import 'package:app/widgets/invoice/invoice_deatil.dart';
import 'package:flutter/material.dart';

import '../../models/invoice.dart';

class InvoiceCard extends StatelessWidget {
  final Invoice invoice;

  const InvoiceCard({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFFF5F5F5), // White Smoke
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => InvoiceDetailsDialog(invoice: invoice),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Date: ${invoice.service.date}',
                style: const TextStyle(
                  color: Color(0xFF0A1F44), // Midnight Blue
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Service: ${invoice.service.serviceType.name}',
                style: const TextStyle(color: Color(0xFF0A1F44)), // Midnight Blue
              ),
              Text(
                'Total: R${invoice.totalAmount}',
                style: const TextStyle(
                  color: Color(0xFF007AFF), // Electric Blue
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
