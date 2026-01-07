import 'package:flutter/material.dart';

class CarSelection extends StatelessWidget {
  final List<dynamic> userCars;
  final Function(Map<String, dynamic>) onCarSelected;

  const CarSelection({super.key, required this.userCars, required this.onCarSelected});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Car',
          style: TextStyle(
            color: Color(0xFFF5F5F5), // White Smoke
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Autocomplete<Map<String, dynamic>>(
          optionsBuilder: (TextEditingValue textEditingValue) {
            return userCars
                .where((car) {
                  return car['predefined_car']['make']
                          .toLowerCase()
                          .contains(textEditingValue.text.toLowerCase()) ||
                      car['predefined_car']['model']
                          .toLowerCase()
                          .contains(textEditingValue.text.toLowerCase());
                })
                .map((car) => car as Map<String, dynamic>)
                .toList();
          },
          displayStringForOption: (car) =>
              '${car['predefined_car']['make']} ${car['predefined_car']['model']}',
          fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
            return TextField(
              controller: controller,
              focusNode: focusNode,
              style: const TextStyle(color: Color(0xFFF5F5F5)), // White Smoke
              decoration: InputDecoration(
                hintText: 'Search your car',
                hintStyle: const TextStyle(color: Color(0xFFB0B0B0)), // Silver Grey
                filled: true,
                fillColor: const Color(0xFF0A1F44), // Midnight Blue
                border: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Color(0xFFC0C0C0), // Metallic Silver
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          },
          onSelected: onCarSelected,
          optionsViewBuilder: (context, onSelected, options) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                child: Container(
                  color: const Color(0xFF0A1F44), // Midnight Blue
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8.0),
                    itemCount: options.length,
                    itemBuilder: (BuildContext context, int index) {
                      final car = options.elementAt(index);
                      return ListTile(
                        title: Text(
                          '${car['predefined_car']['make']} ${car['predefined_car']['model']}',
                          style: const TextStyle(
                              color: Color(0xFFF5F5F5)), // White Smoke
                        ),
                        onTap: () {
                          onSelected(car);
                        },
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
