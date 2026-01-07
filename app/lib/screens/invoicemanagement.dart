import 'dart:convert';

import 'package:app/widgets/invoice/invoice_card.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/invoice.dart';

class InvoiceManagementScreen extends StatefulWidget {
  final int userId;
  const InvoiceManagementScreen({super.key, required this.userId});

  @override
  _InvoiceManagementScreenState createState() =>
      _InvoiceManagementScreenState();
}

class _InvoiceManagementScreenState extends State<InvoiceManagementScreen> with SingleTickerProviderStateMixin {
  String searchQuery = '';

  late Future<List<Invoice>> futureInvoices;
  List<Invoice> filteredInvoices = [];
  List<Invoice> allInvoices = []; 
  List<Invoice> pendingInvoices = []; 
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    fetchInvoices(widget.userId);
  }

  void fetchInvoices(int userId) async {
    final response = await http.get(
        Uri.parse('http://192.168.109.100:8000/api/invoices/$userId/invoices/'));

    if (response.statusCode == 200) {
      List<dynamic> jsonList = json.decode(response.body);
      setState(() {
        allInvoices =
            jsonList.map((json) => Invoice.fromJson(json)).toList();
        filteredInvoices = allInvoices;
        pendingInvoices = allInvoices.where((invoice){
        // "YYYY-MM-DD" format)
        return invoice.status.contains("Pending");
      }).toList();

      });
    } else {
      throw Exception('Failed to load Invoices');
    }
  }


    //Searching for Invoices
    void searchInvoices(String query) {
    setState(() {
      searchQuery = query.toLowerCase();

      // Filter invoices by date
      filteredInvoices = allInvoices.where((invoice) {
        // "YYYY-MM-DD" format)
        return invoice.service.date.toLowerCase().contains(searchQuery) || invoice.service.serviceType.name.toLowerCase().contains(searchQuery);
      }).toList();
    

   pendingInvoices = allInvoices.where((invoice) {
        // "YYYY-MM-DD" format)
        return invoice.service.date.toLowerCase().contains(searchQuery) || invoice.service.serviceType.name.toLowerCase().contains(searchQuery);
      }).toList();
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1F44), // Midnight Blue
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Manage your Invoices',
          style: TextStyle(
            color: Color(0xFFF5F5F5), // White Smoke
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: Colors.red[900],
          onPressed: () {
            // Navigate back to the previous screen
          },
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
              bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF007AFF), // Electric Blue
          tabs: const [
            Tab(text: 'Pending'),
            Tab(text: 'Past'),
          ],
              ),
              ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
          SearchBar(onSearch: searchInvoices),
            
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                Expanded(
              child: ListView(
                children: pendingInvoices
                    .map((invoice) => InvoiceCard(invoice: invoice))
                    .toList(),
              ),
            ),
                Expanded(
              child: ListView(
                children: filteredInvoices
                    .map((invoice) => InvoiceCard(invoice: invoice))
                    .toList(),
              ),
            ),
              ],
            ),
          ),
            
          ],
        ),
      ),
    );
  }
}

class SearchBar extends StatelessWidget {
  final Function(String) onSearch;

  const SearchBar({super.key, required this.onSearch});

  @override
  Widget build(BuildContext context) {
    return TextField(
      style: const TextStyle(color: Color(0xFFF5F5F5)), // White Smoke
      decoration: InputDecoration(
        prefixIcon:
            const Icon(Icons.search, color: Color(0xFF007AFF)), // Electric Blue
        hintText: 'Search invoices...',
        hintStyle: const TextStyle(color: Color(0xFFB0B0B0)), // Silver Grey
        filled: true,
        fillColor: const Color(0xFF0A1F44), // Midnight Blue
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      onChanged: onSearch,
    );
  }
}
