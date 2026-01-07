import 'package:app/models/service_type.dart';
import 'package:flutter/material.dart';


class ServiceTypeSelection extends StatefulWidget {
  final List<ServiceType> serviceTypes;
  final ServiceType? selectedService;
  final Function(ServiceType) onServiceSelected;

  const ServiceTypeSelection({super.key, required this.serviceTypes, this.selectedService, required this.onServiceSelected});

  @override
  _ServiceTypeSelectionState createState() => _ServiceTypeSelectionState();
}

class _ServiceTypeSelectionState extends State<ServiceTypeSelection> {
   ServiceType? _highlightedService;

//For Highlighting the selected recommeded service 
@override
void initState() {
  super.initState();
  if (widget.selectedService != null) {
    for(int i = 0; i< widget.serviceTypes.length; i++ ){
      if(widget.serviceTypes[i].id == widget.selectedService!.id ){
      setState(() {
      _highlightedService = widget.serviceTypes[i];
      });
      }
    }
  }
}

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Service',
          style: TextStyle(
            color: Color(0xFFF5F5F5), // White Smoke
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        ... widget.serviceTypes.map((service) => GestureDetector(

               onTap: () {
                setState(() {
                  _highlightedService = service;
                });
                widget.onServiceSelected(service);
              },
              
              child: Card(
                color: _highlightedService == service
                    ? const Color(0xFF007AFF) // Electric Blue when selected
                    : const Color(0xFFF5F5F5), // White Smoke when not selected
                child: ListTile(
                  title: Text(
                    service.name,
                    style: TextStyle(
                      color: _highlightedService == service
                          ? const Color(0xFFF5F5F5) // White Smoke text when selected
                          : const Color(
                              0xFF0A1F44), // Midnight Blue text when not selected
                    ),
                  ),
                    leading: Icon(
                    Icons.miscellaneous_services,
                    color: _highlightedService == service
                        ? const Color(0xFFF5F5F5) // White Smoke icon when selected
                        : const Color(
                            0xFF0A1F44), // Midnight Blue icon when not selected
                  ),
                ),
              ),
            )),
      ],
    );
  }
}
