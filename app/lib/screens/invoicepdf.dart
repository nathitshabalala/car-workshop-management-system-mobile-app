import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/invoice.dart';

class InvoicePdfGenerator {
  final Invoice invoice;

  InvoicePdfGenerator({required this.invoice});
  int partstotalAmount = 0;
  Future<void> generatePdf() async {
    final pdf = pw.Document();

    final ByteData byteData = await rootBundle.load('assets/images/logo.png');
    final Uint8List logoBytes = byteData.buffer.asUint8List();

    String strTotalAmount = '';
    double totalAmount = 0.0;

    int reportsPerPage = 5; // Number of task reports per page
    int totalParts = 10;
    int totalPages =
        (totalParts / reportsPerPage).ceil(); // Calculate total number of pages

    for (int page = 0; page < totalPages; page++) {

      pdf.addPage(
        pw.MultiPage(
          build: (pw.Context context) => [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header with Company Logo and Name
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                      vertical: 20, horizontal: 40),
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Image(pw.MemoryImage(logoBytes), width: 100),
                      pw.SizedBox(width: 20),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('AutoworxBarnyard',
                              style: pw.TextStyle(
                                  fontSize: 24,
                                  fontWeight: pw.FontWeight.bold)),
                          pw.Text(
                              'Address: 10 Main Road Melville, Johannesburg, Gauteng',
                              style: const pw.TextStyle(fontSize: 14)),
                          pw.Text('Phone: +27 657148240',
                              style: const pw.TextStyle(fontSize: 14)),
                          pw.Text('Email: admin@autoworxbarnyard.co.za',
                              style: const pw.TextStyle(fontSize: 14)),
                        ],
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),

                // Invoice Details using Table for grid format
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 10),
                  child: pw.Table(
                    border: pw.TableBorder.all(
                        color: PdfColors.grey300, width: 0.5),
                    columnWidths: {
                      0: const pw.FlexColumnWidth(1), // Label column
                      1: const pw.FlexColumnWidth(3), // Value column
                    },
                    children: [
                      // Row for Invoice ID
                      pw.TableRow(
                        decoration:
                            const pw.BoxDecoration(color: PdfColors.grey300),
                        children: [
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text('Invoice ID:',
                                style: pw.TextStyle(
                                    fontSize: 16,
                                    fontWeight: pw.FontWeight.bold)),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(
                                'INV${invoice.id}-${invoice.service.date}',
                                style: const pw.TextStyle(fontSize: 16)),
                          ),
                        ],
                      ),
                      // Row for Date
                      pw.TableRow(
                        children: [
                          pw.Container(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text('Date:',
                                style: pw.TextStyle(
                                    fontSize: 16,
                                    fontWeight: pw.FontWeight.bold)),
                          ),
                          pw.Container(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(invoice.service.date,
                                style: const pw.TextStyle(fontSize: 16)),
                          ),
                        ],
                      ),
                      // Row for Customer Name
                      pw.TableRow(
                        children: [
                          pw.Container(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text('Customer Name:',
                                style: pw.TextStyle(
                                    fontSize: 16,
                                    fontWeight: pw.FontWeight.bold)),
                          ),
                          pw.Container(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(
                                '${invoice.service.car.customerDetails.user.name} ${invoice.service.car.customerDetails.user.surname}',
                                style: const pw.TextStyle(fontSize: 16)),
                          ),
                        ],
                      ),
                      // Row for Phone
                      pw.TableRow(
                        children: [
                          pw.Container(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text('Phone:',
                                style: pw.TextStyle(
                                    fontSize: 16,
                                    fontWeight: pw.FontWeight.bold)),
                          ),
                          pw.Container(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(
                                invoice.service.car.customerDetails.user.phone,
                                style: const pw.TextStyle(fontSize: 16)),
                          ),
                        ],
                      ),
                      // Row for Email
                      pw.TableRow(
                        children: [
                          pw.Container(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text('Email:',
                                style: pw.TextStyle(
                                    fontSize: 16,
                                    fontWeight: pw.FontWeight.bold)),
                          ),
                          pw.Container(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(
                                invoice.service.car.customerDetails.user.email,
                                style: const pw.TextStyle(fontSize: 16)),
                          ),
                        ],
                      ),
                      // Row for Address
                      pw.TableRow(
                        children: [
                          pw.Container(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text('Address:',
                                style: pw.TextStyle(
                                    fontSize: 16,
                                    fontWeight: pw.FontWeight.bold)),
                          ),
                          pw.Container(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(
                                '${invoice.service.car.customerDetails.user.streetAddress}, ${invoice.service.car.customerDetails.user.city}, ${invoice.service.car.customerDetails.user.postalCode}',
                                style: const pw.TextStyle(fontSize: 16)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                pw.SizedBox(height: 20),

                // Banking Details using Table for grid format
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 10),
                  child: pw.Table(
                    border:
                        pw.TableBorder.all(color: PdfColors.amber200, width: 2),
                    columnWidths: {
                      0: const pw.FixedColumnWidth(150),
                      1: const pw.FlexColumnWidth(150),
                    },
                    children: [
                      pw.TableRow(
                        decoration:
                            const pw.BoxDecoration(color: PdfColors.grey300),
                        children: [
                          pw.Text('Banking Details:',
                              style: pw.TextStyle(
                                  fontSize: 18,
                                  fontWeight: pw.FontWeight.bold)),
                          pw.Text('',
                              style: const pw.TextStyle(
                                  fontSize: 16)), // Empty cell for alignment
                        ],
                      ),
                      pw.TableRow(
                        children: [
                          pw.Text('Bank Name:',
                              style: pw.TextStyle(
                                  fontSize: 16,
                                  fontWeight: pw.FontWeight.bold)),
                          pw.Text('FNB',
                              style: const pw.TextStyle(fontSize: 16)),
                        ],
                      ),
                      pw.TableRow(
                        children: [
                          pw.Text('Account Number:',
                              style: pw.TextStyle(
                                  fontSize: 16,
                                  fontWeight: pw.FontWeight.bold)),
                          pw.Text('62912630474',
                              style: const pw.TextStyle(fontSize: 16)),
                        ],
                      ),
                      pw.TableRow(
                        children: [
                          pw.Text('Branch Code:',
                              style: pw.TextStyle(
                                  fontSize: 16,
                                  fontWeight: pw.FontWeight.bold)),
                          pw.Text('250655',
                              style: const pw.TextStyle(fontSize: 16)),
                        ],
                      ),
                      pw.TableRow(
                        children: [
                          pw.Text('Account Type:',
                              style: pw.TextStyle(
                                  fontSize: 16,
                                  fontWeight: pw.FontWeight.bold)),
                          pw.Text('Cheque',
                              style: const pw.TextStyle(fontSize: 16)),
                        ],
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),

                // Service Details
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 10),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Car:',
                          style: pw.TextStyle(
                              fontSize: 20, fontWeight: pw.FontWeight.bold)),
                      pw.Text(
                          'Car Make: ${invoice.service.car.predefinedCar.make}',
                          style: const pw.TextStyle(fontSize: 16)),
                      pw.Text(
                          'Model: ${invoice.service.car.predefinedCar.model}',
                          style: const pw.TextStyle(fontSize: 16)),
                      pw.Text('Year: ${invoice.service.car.predefinedCar.year}',
                          style: const pw.TextStyle(fontSize: 16)),
                      pw.Text('Registration No: ${invoice.service.car.regNo}',
                          style: const pw.TextStyle(fontSize: 16)),
                      pw.SizedBox(height: 10),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),

                // Tasks
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 10),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Service Labour:',
                        style: pw.TextStyle(
                            fontSize: 18, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Divider(),
                      pw.SizedBox(height: 10),
                      pw.Table(
                        border: pw.TableBorder.all(
                            color: PdfColors.grey, width: 0.5),
                        columnWidths: {
                          0: const pw.FlexColumnWidth(1), // Task number column
                          1: const pw.FlexColumnWidth(
                              4), // Task description column
                        },
                        children: [
                          // Header Row
                          pw.TableRow(
                            decoration: const pw.BoxDecoration(
                                color: PdfColors.grey300),
                            children: [
                              pw.Padding(
                                padding: const pw.EdgeInsets.all(8),
                                child: pw.Text('Task No.',
                                    style: pw.TextStyle(
                                        fontWeight: pw.FontWeight.bold)),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.all(8),
                                child: pw.Text('Task Description',
                                    style: pw.TextStyle(
                                        fontWeight: pw.FontWeight.bold)),
                              ),
                            ],
                          ),
                          // Data Rows
                          ...invoice.service.serviceType.predefinedTasks
                              .map((task) {
                            final taskIndex = invoice
                                    .service.serviceType.predefinedTasks
                                    .indexOf(task) +
                                1;
                            return pw.TableRow(
                              children: [
                                pw.Padding(
                                  padding: const pw.EdgeInsets.all(8),
                                  child: pw.Text(taskIndex.toString()),
                                ),
                                pw.Padding(
                                  padding: const pw.EdgeInsets.all(8),
                                  child: pw.Text(task.description),
                                ),
                              ],
                            );
                          }).toList(),
                        ],
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),

                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 10),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Parts Used:',
                        style: pw.TextStyle(
                            fontSize: 20, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Divider(thickness: 1, color: PdfColors.grey),
                      pw.SizedBox(height: 10),
                      pw.Table(
                        border: pw.TableBorder.all(
                            color: PdfColors.grey, width: 0.5),
                        columnWidths: {
                          0: const pw.FlexColumnWidth(3),
                          1: const pw.FlexColumnWidth(1),
                          2: const pw.FlexColumnWidth(2),
                        },
                        children: [
                          pw.TableRow(
                            decoration: const pw.BoxDecoration(
                                color: PdfColors.grey300),
                            children: [
                              pw.Padding(
                                padding: const pw.EdgeInsets.all(8),
                                child: pw.Text('Part Name',
                                    style: pw.TextStyle(
                                        fontWeight: pw.FontWeight.bold)),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.all(8),
                                child: pw.Text('Quantity',
                                    style: pw.TextStyle(
                                        fontWeight: pw.FontWeight.bold)),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.all(8),
                                child: pw.Text('Price',
                                    style: pw.TextStyle(
                                        fontWeight: pw.FontWeight.bold)),
                              ),
                            ],
                          ),
                          // Data Rows
                          ...invoice.partInvoices.map((partInvoice) {
                            final part = invoice
                                .service.serviceType.predefinedParts
                                .firstWhere(
                              (predefinedPart) =>
                                  predefinedPart.id ==
                                  partInvoice.part.predefinedPart,
                            );

                            double totalPartCost = invoice.partInvoices
                                .fold(0.0, (sum, partInvoice) {
                              invoice
                                  .service.serviceType.predefinedParts
                                  .firstWhere(
                                (predefinedPart) =>
                                    predefinedPart.id ==
                                    partInvoice.part.predefinedPart,
                              );

                              return sum + double.parse(partInvoice.price);
                            });

                            totalAmount = double.parse(invoice.totalAmount) +
                                totalPartCost;
                            strTotalAmount = totalAmount.toString();

                            return pw.TableRow(
                              children: [
                                pw.Padding(
                                  padding: const pw.EdgeInsets.all(8),
                                  child: pw.Text(part.name),
                                ),
                                pw.Padding(
                                  padding: const pw.EdgeInsets.all(8),
                                  child:
                                      pw.Text(partInvoice.quantity.toString()),
                                ),
                                pw.Padding(
                                  padding: const pw.EdgeInsets.all(8),
                                  child: pw.Text('R${partInvoice.price}'),
                                ),
                              ],
                            );
                          }).toList(),
                        ],
                      ),
                    ],
                  ),
                ),

                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 10),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Divider(),
                      pw.Text('Overview:',
                          style: pw.TextStyle(
                              fontSize: 20, fontWeight: pw.FontWeight.bold)),
                      pw.Text('Service: ${invoice.service.serviceType.name}',
                          style: const pw.TextStyle(fontSize: 16)),
                      pw.Text('Labor Fees: \R${invoice.laborFees}',
                          style: const pw.TextStyle(fontSize: 16)),
                      pw.Text('Tax: \R${invoice.tax}',
                          style: const pw.TextStyle(fontSize: 16)),
                      pw.Text('Total Amount: \R $strTotalAmount',
                          style: pw.TextStyle(
                              fontSize: 18, fontWeight: pw.FontWeight.bold)),
                      pw.Text('Status: ${invoice.status}',
                          style: const pw.TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),
              ],
            )
          ],
        ),
      );

      await Printing.layoutPdf(
          onLayout: (PdfPageFormat format) async => pdf.save());
    }
  }
}
