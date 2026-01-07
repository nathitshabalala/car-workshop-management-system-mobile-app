import 'package:flutter/material.dart';

import '../../models/invoice.dart';
import '../../screens/invoicepdf.dart';

class InvoiceDetailsDialog extends StatelessWidget {
  //final Map<String, dynamic> invoice;
  final Invoice invoice;

  const InvoiceDetailsDialog({super.key, required this.invoice});
  
  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFF5F5F5), // White Smoke
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Summarized Invoice',
              style: TextStyle(
                color: Color(0xFF0A1F44), // Midnight Blue
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Date: ${invoice.service.date}',
              style: const TextStyle(color: Color(0xFF0A1F44)), // Midnight Blue
            ),
            Text(
              'Service: ${invoice.service.serviceType.name}',
              style: const TextStyle(color: Color(0xFF0A1F44)), // Midnight Blue
            ),
            Text(
              'Status: ${invoice.status}',
              style: const TextStyle(color: Color(0xFF0A1F44)), // Midnight Blue
            ),
            const SizedBox(height: 10),
            const Divider(color: Color(0xFF0A1F44)), // Midnight Blue
            const SizedBox(height: 10),
            const Text(
              'Parts',
              style: TextStyle(color: Color(0xFF0A1F44)), // Midnight Blue
            ),

            Row(
              
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: ListView(
                    shrinkWrap: true,
                    children: invoice.partInvoices.map((invoiceParts) {
                      return Text(
                        invoiceParts.price.isNotEmpty
                            ? '${invoiceParts.part.predefinedPartName} : R ${invoiceParts.price}'
                            : 'No Parts available',
                        style: const TextStyle(color: Colors.black),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
            Text(
              'Labor: R${invoice.laborFees}',
              style: const TextStyle(color: Color(0xFF0A1F44)), // Midnight Blue
            ),
            Text(
              'Taxes: R${invoice.tax}',
              style: const TextStyle(color: Color(0xFF0A1F44)), // Midnight Blue
            ),
            const SizedBox(height: 10),
            Text(
              'Total: R${invoice.totalAmount}',
              style: const TextStyle(
                color: Color(0xFF007AFF), // Electric Blue
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[200],
                    foregroundColor: const Color(0xFF151C24), // Electric Blue
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                  InvoicePdfGenerator(invoice: invoice).generatePdf();
                  },
                  child: Text(
                    'View PDF',
                    style: TextStyle(
                      color: Colors.green[900],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
