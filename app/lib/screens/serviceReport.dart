import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:http/http.dart' as http;

class ServiceReportPdfGenerator {
  final Map<String, dynamic> serviceReport;

  ServiceReportPdfGenerator({required this.serviceReport});

Future<pw.MemoryImage> loadImageFromAsset(String path) async {
  final ByteData data = await rootBundle.load(path);
  return pw.MemoryImage(data.buffer.asUint8List());
}

Future<void> generatePdf() async {

Future<Uint8List> _downloadImage(String imageUrl) async {
    final response = await http.get(Uri.parse(imageUrl));
    if (response.statusCode == 200) {
      return response.bodyBytes;
    } else {
      throw Exception('Failed to load image');
    }
  }

Future<pw.MemoryImage> loadImageFromAsset(String path) async {
  final ByteData data = await rootBundle.load(path);
  return pw.MemoryImage(data.buffer.asUint8List());
}

if(serviceReport['task_reports'] !=null){
  final taskReports = serviceReport['task_reports'] as List<dynamic>;

  List<Uint8List?> images = [];
  for (var taskReport in taskReports) {
    String? imageUrl = taskReport['Images'] as String?;
    if (imageUrl != null) {
      Uint8List? imageData = await _downloadImage(imageUrl);
      images.add(imageData);
    } else {
      images.add(null);
    }
  }


  final ByteData byteData = await rootBundle.load('assets/images/logo.png');
  final Uint8List logoBytes = byteData.buffer.asUint8List();

    final pdf = pw.Document();
    final service = serviceReport['service'] as Map<String, dynamic>;
    final car = service['car'] as Map<String, dynamic>;
    final customer = (car['customer_details'] as Map<String, dynamic>)['user'] as Map<String, dynamic>;
    final serviceType = service['service_type'] as Map<String, dynamic>;
    
  final String currentDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

  int reportsPerPage = 5; // Number of task reports per page
  int totalReports = taskReports.length;
  int totalPages = (totalReports / reportsPerPage).ceil(); 
  
  for (int page = 0; page < totalPages; page++) { 
  final start = page * reportsPerPage;
  final end = (start + reportsPerPage < totalReports) ? start + reportsPerPage : totalReports;

  pdf.addPage(
    pw.MultiPage(
      build: (pw.Context context) => [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Header Section with Logo and Date
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Image(pw.MemoryImage(logoBytes), height: 50), // Logo image
                pw.Text(
                  "Autoworx Barnyard Online",
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(
                  'Date: $currentDate',
                  style: const pw.TextStyle(fontSize: 12),
                ),
              ],
            ),
            pw.SizedBox(height: 20),

            // Section: Service Information
            pw.Text('Service Information', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.Divider(),
            pw.SizedBox(height: 10),
            pw.Text('Service: ${serviceType['name']}', style: const pw.TextStyle(fontSize: 16)),
            pw.Text('Car Make: ${car['predefined_car']['make']}', style: const pw.TextStyle(fontSize: 16)),
            pw.Text('Car Model: ${car['predefined_car']['model']}', style: const pw.TextStyle(fontSize: 16)),
            pw.Text('Registration No: ${car['reg_no']}', style: const pw.TextStyle(fontSize: 16)),
            pw.Text('Service Status: ${service['status']}', style: const pw.TextStyle(fontSize: 16)),
            pw.SizedBox(height: 20),

            // Section: Customer Information
            pw.Text('Customer Information', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.Divider(),
            pw.SizedBox(height: 10),
            pw.Text('Name: ${customer['name']} ${customer['surname']}', style: const pw.TextStyle(fontSize: 16)),
            pw.Text('Phone: ${customer['phone']}', style: const pw.TextStyle(fontSize: 16)),
            pw.Text('Email: ${customer['email']}', style: const pw.TextStyle(fontSize: 16)),
            pw.SizedBox(height: 20),

            // Section: Task Reports
            pw.Text('Task Reports', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.Divider(),
            pw.SizedBox(height: 10),
            
            // Paginated Task Reports
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: List<pw.Widget>.generate(end - start, (index) {
                final taskReport = taskReports[start + index] as Map<String, dynamic>;
                final imageData = images[start + index]; // Preloaded image data
                DateTime dateTime = DateTime.parse(taskReport['date_completed']);
                String reportDate = DateFormat('yyyy-MM-dd').format(dateTime);
                return pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Comments: ${taskReport['Comments']}', style: const pw.TextStyle(fontSize: 16)),
                    pw.Text('Date: $reportDate', style: const pw.TextStyle(fontSize: 16)),
                    pw.Text('Status: ${taskReport['status'] ? 'Completed' : 'Pending'}', style: const pw.TextStyle(fontSize: 16)),
                    pw.SizedBox(height: 10),
                    imageData != null
                        ? pw.Image(
                            pw.MemoryImage(imageData),
                            height: 80,
                            width: 80,
                          )
                        : pw.Text('No image', style: pw.TextStyle(fontSize: 14, fontStyle: pw.FontStyle.italic)),
                    pw.SizedBox(height: 20),
                  ],
                );
              }),
            ),
          ],
        ),
      ],
    ),
  );
}
  await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());

  }else{

    final ByteData byteData = await rootBundle.load('assets/images/logo.png');
  final Uint8List logoBytes = byteData.buffer.asUint8List();

    final pdf = pw.Document();
    final service = serviceReport['service'] as Map<String, dynamic>;
    final car = service['car'] as Map<String, dynamic>;
    final customer = (car['customer_details'] as Map<String, dynamic>)['user'] as Map<String, dynamic>;
    final serviceType = service['service_type'] as Map<String, dynamic>;
    
  final String currentDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

  int reportsPerPage = 5; // Number of task reports per page
  int totalReports = 2;
  int totalPages = (totalReports / reportsPerPage).ceil(); // Calculate total number of pages

  for (int page = 0; page < totalPages; page++) { 

  pdf.addPage(
    pw.MultiPage(
      build: (pw.Context context) => [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Header Section with Logo and Date
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Image(pw.MemoryImage(logoBytes), height: 50), // Logo image
                pw.Text(
                  "Autoworx Barnyard Online",
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(
                  'Date: $currentDate',
                  style: const pw.TextStyle(fontSize: 12),
                ),
              ],
            ),
            pw.SizedBox(height: 20),

            // Section: Service Information
            pw.Text('Service Information', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.Divider(),
            pw.SizedBox(height: 10),
            pw.Text('Service: ${serviceType['name']}', style: const pw.TextStyle(fontSize: 16)),
            pw.Text('Car Make: ${car['predefined_car']['make']}', style: const pw.TextStyle(fontSize: 16)),
            pw.Text('Car Model: ${car['predefined_car']['model']}', style: const pw.TextStyle(fontSize: 16)),
            pw.Text('Registration No: ${car['reg_no']}', style: const pw.TextStyle(fontSize: 16)),
            pw.Text('Service Status: ${service['status']}', style: const pw.TextStyle(fontSize: 16)),
            pw.SizedBox(height: 20),

            // Section: Customer Information
            pw.Text('Customer Information', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.Divider(),
            pw.SizedBox(height: 10),
            pw.Text('Name: ${customer['name']} ${customer['surname']}', style: const pw.TextStyle(fontSize: 16)),
            pw.Text('Phone: ${customer['phone']}', style: const pw.TextStyle(fontSize: 16)),
            pw.Text('Email: ${customer['email']}', style: const pw.TextStyle(fontSize: 16)),
            pw.SizedBox(height: 20),

            // Section: Task Reports
            pw.Text('Task Reports', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.Divider(),
            pw.SizedBox(height: 10),
            pw.Text('No updatedTask Reports', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            
            // Paginated Task Reports
            
          ],
        ),
      ],
    ),
  );
}
  await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());  
  }
}
}