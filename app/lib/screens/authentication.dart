import 'package:app/screens/mechanictasks.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'home.dart';

class AuthenticationScreen extends StatelessWidget {
  const AuthenticationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: const Color(0xFF0A1F44), // Midnight Blue
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: const Text(
              '      Autoworx Barnyard Online',
              style: TextStyle(
                color: Colors.yellow, // White Smoke
                fontWeight: FontWeight.bold,
              ),
            ),
            bottom: const TabBar(
              indicatorColor: Color(0xFF007AFF), // Electric Blue
              tabs: [
                Tab(text: 'Login'),
                Tab(text: 'Register'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              LoginForm(),
              const RegistrationForm(),
            ],
          ),
        ),
      ),
    );
  }
}

class LoginForm extends StatelessWidget {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  LoginForm({super.key});

  Future<void> _login(BuildContext context) async {
    final String email = emailController.text;
    final String password = passwordController.text;

    final response = await http.post(
      Uri.parse('http://192.168.109.100:8000/api/users/login/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final int userId = data['user_id'];
      final String role = data['role'];
      //  Navigator.push(
      //       context,
      //       MaterialPageRoute(
      //         builder: (context) => HomePage(userId: userId),
      //       ),
      //     );
      if (role == 'Customer') {
        // Navigate to CarDashboard with userId
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => HomePage(userId: userId),
          ),
        );
      } else if (role == 'Mechanic') {
        // Navigate to TaskManagementScreen with userId
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TaskManagementScreen(mechanicId: userId),
          ),
        );
      }
    } else {
      // Handle login error
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login failed. Please try again')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView(
        children: [
          const LogoSection(title: "Welcome Back!"),
          const SizedBox(height: 20),
          InputField(
            controller: emailController,
            hintText: 'Email',
            icon: Icons.email,
          ),
          const SizedBox(height: 10),
          InputField(
            controller: passwordController,
            hintText: 'Password',
            icon: Icons.lock,
            isPassword: true,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF007AFF), // Electric Blue
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => _login(context),
            child: const Center(
              child: Text(
                'Login',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          // TextButton(
          //   onPressed: () {
          //     // Handle forgot password action
          //   },
          //   child: const Text(
          //     'Forgot Password?',
          //     style: TextStyle(
          //       color: Color(0xFF007AFF), // Electric Blue
          //     ),
          //   ),
          // ),
          // const SizedBox(height: 20),
          // Center(
          //   child: TextButton(
          //     onPressed: () {
          //       // Switch to registration screen
          //     },
          //     child: const Text(
          //       "Don’t have an account? Sign Up",
          //       style: TextStyle(
          //         color: Color(0xFF007AFF), // Electric Blue
          //       ),
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }
}

class RegistrationForm extends StatefulWidget {
  const RegistrationForm({super.key});

  @override
  _RegistrationFormState createState() => _RegistrationFormState();
}

class _RegistrationFormState extends State<RegistrationForm> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController surnameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController streetAddressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController postalCodeController = TextEditingController();
  bool agreeToTerms = true;

  Future<void> _register(BuildContext context) async {
    final String name = nameController.text;
    final String surname = surnameController.text;
    final String phone = phoneController.text;
    final String email = emailController.text;
    final String password = passwordController.text;
    final String streetAddress = streetAddressController.text;
    final String city = cityController.text;
    final String postalCode = postalCodeController.text;

    final response = await http.post(
      Uri.parse('http://192.168.109.100:8000/api/users/customer/create/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user': {
          'name': name,
          'surname': surname,
          'phone': phone,
          'email': email,
          'street_address': streetAddress,
          'city': city,
          'postal_code': int.parse(postalCode),
        },
        'password': password,
      }),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      final int userId = data['user']['id'];
      // Navigate to CarDashboard with userId
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => HomePage(userId: userId),
        ),
      );
    } else {
      // Handle registration error
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registration failed. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView(
        children: [
          const LogoSection(title: "Create Account"),
          const SizedBox(height: 20),
          InputField(
            controller: nameController,
            hintText: 'Full Name',
            icon: Icons.person,
          ),
          const SizedBox(height: 10),
          InputField(
            controller: surnameController,
            hintText: 'Surname',
            icon: Icons.person,
          ),
          const SizedBox(height: 10),
          InputField(
            controller: phoneController,
            hintText: 'Phone Number',
            icon: Icons.phone,
          ),
          const SizedBox(height: 10),
          InputField(
            controller: emailController,
            hintText: 'Email',
            icon: Icons.email,
          ),
          const SizedBox(height: 10),
          InputField(
            controller: streetAddressController,
            hintText: 'Street Address',
            icon: Icons.home,
          ),
          const SizedBox(height: 10),
          InputField(
            controller: cityController,
            hintText: 'City',
            icon: Icons.location_city,
          ),
          const SizedBox(height: 10),
          InputField(
            controller: postalCodeController,
            hintText: 'Postal Code',
            icon: Icons.mail,
          ),
          const SizedBox(height: 10),
          InputField(
            controller: passwordController,
            hintText: 'Password',
            icon: Icons.lock,
            isPassword: true,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF007AFF), // Electric Blue
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: agreeToTerms ? () => _register(context) : null,
            child: const Center(
              child: Text(
                'Register',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Row(
            children: [
              Checkbox(
                value: agreeToTerms,
                onChanged: (value) {
                  setState(() {
                    agreeToTerms = value ?? false;
                  });
                },
              ),
              const Expanded(
                child: Text(
                  'I agree to the terms and conditions',
                  style: TextStyle(
                    color: Color(0xFFB0B0B0), // Silver Grey
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Center(
            child: TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const AuthenticationScreen()),
                );
              },
              child: const Text(
                "Already have an account? Log In",
                style: TextStyle(
                  color: Color(0xFF007AFF), // Electric Blue
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LogoSection extends StatelessWidget {
  final String title;

  const LogoSection({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // const Icon(
        //   Icons.car_repair,
        //   color: Color(0xFFF5F5F5), // White Smoke
        //   size: 80,
        // ),
        Image.asset(
          'assets/images/logo.png',
          height: 125,
        ),
        const SizedBox(height: 10),
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFFF5F5F5), // White Smoke
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final bool isPassword;

  const InputField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.icon,
    this.isPassword = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: const TextStyle(color: Color(0xFFF5F5F5)), // White Smoke
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: Color(0xFFB0B0B0)), // Silver Grey
        prefixIcon: Icon(icon, color: const Color(0xFF007AFF)), // Electric Blue
        filled: true,
        fillColor: const Color(0xFF1C3A6B), // Darker Blue
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
