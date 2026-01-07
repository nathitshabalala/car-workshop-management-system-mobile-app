import 'package:flutter/material.dart';

class CarDetailsSection extends StatelessWidget {
  final String carMake;
  final String carModel;
  final int carYear;
  final String reg_no;

  const CarDetailsSection({super.key, 
    required this.carMake,
    required this.carModel,
    required this.carYear,
    required this.reg_no,
  });

  @override
  Widget build(BuildContext context) {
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
            'Car Details',
            style: TextStyle(
              color: Color(0xFF0A1F44),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Make: $carMake',
                style: const TextStyle(
                  color: Color(0xFF0A1F44),
                ),
              ),
              Text(
                'Model: $carModel',
                style: const TextStyle(
                  color: Color(0xFF0A1F44),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Year: $carYear',
                style: const TextStyle(
                  color: Color(0xFF0A1F44),
                ),
              ),
              Text(
                'Registration No: $reg_no',
                style: const TextStyle(
                  color: Color(0xFF0A1F44),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
