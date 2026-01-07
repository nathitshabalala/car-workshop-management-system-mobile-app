import 'package:app/screens/authentication.dart';
import 'package:flutter/material.dart';

void main() => runApp(const CarServiceApp());

class CarServiceApp extends StatelessWidget {
  const CarServiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        title: 'Car Service App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: const AuthenticationScreen());
  }
}
