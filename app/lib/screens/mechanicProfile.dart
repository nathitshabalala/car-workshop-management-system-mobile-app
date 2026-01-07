// import 'package:app/screens/appointmentmanagement.dart';
// import 'package:app/screens/dashboard.dart';
// import 'package:app/screens/home.dart';
// import 'package:app/screens/servicerequest.dart';
// import 'package:app/screens/servicetracking.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// import 'authentication.dart';
// import 'quoteapproval.dart';

// class MechanicProfileManagementScreen extends StatefulWidget {
//   final int userId;

//   const MechanicProfileManagementScreen({super.key, required this.userId});

//   @override
//   _MechanicProfileManagementScreenState createState() =>
//       _MechanicProfileManagementScreenState();
// }

// class _MechanicProfileManagementScreenState
//     extends State<MechanicProfileManagementScreen> {
//   String name = "John Doe";
//   String email = "johndoe@example.com";
//   String phoneNumber = "+1234567890";
//   String password = "password";
//   String streetAddress = "";
//   String city = "";
//   String postalCode = "";
//   bool _isLoading = true;

//   late TextEditingController nameController;
//   late TextEditingController emailController;
//   late TextEditingController phoneNumberController;
//   late TextEditingController passwordController;
//   late TextEditingController streetAddressController;
//   late TextEditingController cityController;
//   late TextEditingController postalCodeController;

//   @override
//   void initState() {
//     super.initState();
//     nameController = TextEditingController(text: name);
//     emailController = TextEditingController(text: email);
//     phoneNumberController = TextEditingController(text: phoneNumber);
//     passwordController = TextEditingController(text: password);
//     streetAddressController = TextEditingController(text: streetAddress);
//     cityController = TextEditingController(text: city);
//     postalCodeController = TextEditingController(text: postalCode);
//     fetchProfile();
//   }

//   void _onItemTapped(int index) {
//     setState(() {});

//     switch (index) {
//       case 0:
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => CarDashboard(userId: widget.userId),
//           ),
//         );
//         break;
//       case 1:
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => ServiceRequestScreen(
//               userId: widget.userId,
//               selectedService: null,
//             ),
//           ),
//         );
//         break;
//       case 2:
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) =>
//                 AppointmentManagementScreen(userId: widget.userId),
//           ),
//         );
//         break;
//       case 3:
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) =>
//                 MechanicProfileManagementScreen(userId: widget.userId),
//           ),
//         );
//         break;
//     }
//   }

//   void editProfilePicture() {
//     // Handle profile picture editing
//   }

//   Future<void> fetchProfile() async {
//     final response = await http.get(Uri.parse(
//         'http://169.254.243.254:8000/api/users/mechanic/${widget.userId}/'));
//     if (response.statusCode == 200) {
//       final data = json.decode(response.body);
//       setState(() {
//         name = data['user']['name'];
//         email = data['user']['email'];
//         phoneNumber = data['user']['phone'];
//         streetAddress = data['user']['street_address'];
//         city = data['user']['city'];
//         postalCode = data['user']['postal_code'];
//         nameController.text = name;
//         emailController.text = email;
//         phoneNumberController.text = phoneNumber;
//         streetAddressController.text = streetAddress;
//         cityController.text = city;
//         postalCodeController.text = postalCode;
//       });
//     } else {
//       throw Exception('Failed to load profile');
//     }
//   }

//   Future<void> checkLatestServiceStatus() async {
//     try {
//       final response = await http.get(Uri.parse(
//           'http://169.254.243.254:8000/api/services/user/${widget.userId}/latest_service/'));

//       if (response.statusCode == 200) {
//         Map<String, dynamic> responseData = jsonDecode(response.body);
//         List<dynamic> services = responseData['latest_services'];

//         // Check for 'In Progress' service first
//         var inProgressService = services.firstWhere(
//           (service) => service['status'] == 'In Progress',
//           orElse: () => null,
//         );

//         if (inProgressService != null) {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(
//               builder: (context) => ServiceTrackingScreen(
//                 userId: widget.userId,
//                 serviceId: inProgressService['id'],
//               ),
//             ),
//           );
//           return;
//         }

//         // If no 'In Progress' service, check for 'Requested' service
//         var requestedService = services.firstWhere(
//           (service) => service['status'] == 'Requested',
//           orElse: () => null,
//         );

//         if (requestedService != null) {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(
//               builder: (context) => QuoteApprovalScreen(
//                 userId: widget.userId,
//                 serviceId: requestedService['id'],
//               ),
//             ),
//           );
//           return;
//         }

//         // If no 'In Progress' or 'Requested' services, stay on current screen
//         setState(() {
//           _isLoading = false;
//         });
//       } else {
//         setState(() {
//           _isLoading = false;
//         });
//         print('Failed to load services: ${response.statusCode}');
//       }
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//       });
//       print('Error fetching services: $e');
//     }
//   }

//   void saveChanges() async {
//     Map<String, dynamic> updatedFields = {};

//     if (nameController.text != name) {
//       updatedFields['name'] = nameController.text;
//     }
//     if (emailController.text != email) {
//       updatedFields['email'] = emailController.text;
//     }
//     if (phoneNumberController.text != phoneNumber) {
//       updatedFields['phone'] = phoneNumberController.text;
//     }
//     if (streetAddressController.text.isNotEmpty) {
//       updatedFields['street_address'] = streetAddressController.text;
//     }
//     if (cityController.text.isNotEmpty) {
//       updatedFields['city'] = cityController.text;
//     }
//     if (postalCodeController.text.isNotEmpty) {
//       updatedFields['postal_code'] = postalCodeController.text;
//     }

//     Map<String, dynamic> requestBody = {
//       'user': updatedFields,
//       'password': passwordController.text,
//     };

//     if (updatedFields.isEmpty && passwordController.text == password) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
//         content: Text('No changes made'),
//       ));
//       return;
//     }

//     final response = await http.patch(
//       Uri.parse(
//           'http://169.254.243.254:8000/api/users/customer/${widget.userId}/'),
//       headers: <String, String>{
//         'Content-Type': 'application/json; charset=UTF-8',
//       },
//       body: jsonEncode(requestBody),
//     );

//     if (response.statusCode == 200) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
//         content: Text('Changes saved successfully!'),
//       ));
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
//         content: Text('Failed to save changes'),
//       ));
//     }
//   }

//   void logout(BuildContext context) {
//     Navigator.pushReplacement(
//       context,
//       MaterialPageRoute(builder: (context) => const AuthenticationScreen()),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         foregroundColor: Colors.red[900],
//         backgroundColor: const Color(0xFF0A1F44),
//         title: const Text(
//           "Update your Profile",
//           style: TextStyle(color: Colors.white),
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(
//               Icons.home,
//               size: 35,
//             ),
//             color: Colors.red[900], // Metallic Silver
//             onPressed: () {
//               Navigator.pop(context);
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                     builder: (context) => HomePage(
//                           userId: widget.userId,
//                         )),
//               );
//             },
//           ),
//         ],
//       ),

//       backgroundColor: const Color(0xFF0A1F44), // Midnight Blue

//       drawer: Drawer(
//         child: ListView(
//           padding: EdgeInsets.zero,
//           children: <Widget>[
//             DrawerHeader(
//               decoration: const BoxDecoration(
//                 color: Color(0xFF0A1F44),
//               ),
//               child: Center(
//                 child: Container(
//                   width: 225.0,
//                   height: 175.0,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(50.0),
//                     image: const DecorationImage(
//                       image: AssetImage('assets/images/logo.png'),
//                       fit: BoxFit.cover,
//                     ),
//                   ),
//                 ),
//               ),
//             ),

//             ListTile(
//               leading: const Icon(Icons.contact_mail),
//               title: const Text('Contact Us'),
//               onTap: () {
//                 //Navigator.pop(context);
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.info),
//               title: const Text('About Us'),
//               onTap: () {
//                 //Navigator.pop(context);
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.privacy_tip),
//               title: const Text('Privacy Policy'),
//               onTap: () {
//                 //Navigator.pop(context);
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.logout),
//               title: const Text('Logout'),
//               onTap: () {
//                 logout(context);
//               },
//             ),
//           ],
//         ),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: ListView(
//           children: [
//             ProfileDetails(
//               nameController: nameController,
//               emailController: emailController,
//               phoneNumberController: phoneNumberController,
//               passwordController: passwordController,
//               streetAddressController: streetAddressController,
//               cityController: cityController,
//               postalCodeController: postalCodeController,
//               onEditPicture: editProfilePicture,
//             ),
//             const SizedBox(height: 20),
//             SaveChangesButton(onSave: saveChanges),
//             const SizedBox(height: 10),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class ProfileDetails extends StatelessWidget {
//   final TextEditingController nameController;
//   final TextEditingController emailController;
//   final TextEditingController phoneNumberController;
//   final TextEditingController passwordController;
//   final TextEditingController streetAddressController;
//   final TextEditingController cityController;
//   final TextEditingController postalCodeController;
//   final VoidCallback onEditPicture;

//   const ProfileDetails({
//     super.key,
//     required this.nameController,
//     required this.emailController,
//     required this.phoneNumberController,
//     required this.passwordController,
//     required this.streetAddressController,
//     required this.cityController,
//     required this.postalCodeController,
//     required this.onEditPicture,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         CircleAvatar(
//           radius: 50,
//           backgroundImage:
//               const AssetImage('assets/profile.png'), // Placeholder image
//           child: Align(
//             alignment: Alignment.bottomRight,
//             child: IconButton(
//               icon: const Icon(Icons.edit),
//               color: const Color(0xFF007AFF), // Electric Blue
//               onPressed: onEditPicture,
//             ),
//           ),
//         ),
//         const SizedBox(height: 20),
//         ProfileField(
//           label: 'Name',
//           controller: nameController,
//           icon: Icons.person,
//         ),
//         const SizedBox(height: 10),
//         ProfileField(
//           label: 'Email',
//           controller: emailController,
//           icon: Icons.email,
//         ),
//         const SizedBox(height: 10),
//         ProfileField(
//           label: 'Phone Number',
//           controller: phoneNumberController,
//           icon: Icons.phone,
//         ),
//         const SizedBox(height: 10),
//         ProfileField(
//           label: 'Password',
//           controller: passwordController,
//           icon: Icons.lock,
//           obscureText: false,
//         ),
//         const SizedBox(height: 10),
//         ProfileField(
//           label: 'Street Address',
//           controller: streetAddressController,
//           icon: Icons.location_on,
//         ),
//         const SizedBox(height: 10),
//         ProfileField(
//           label: 'City',
//           controller: cityController,
//           icon: Icons.location_city,
//         ),
//         const SizedBox(height: 10),
//         ProfileField(
//           label: 'Postal Code',
//           controller: postalCodeController,
//           icon: Icons.mail,
//         ),
//       ],
//     );
//   }
// }

// class ProfileField extends StatelessWidget {
//   final String label;
//   final TextEditingController controller;
//   final IconData icon;
//   final bool obscureText;

//   const ProfileField({
//     super.key,
//     required this.label,
//     required this.controller,
//     required this.icon,
//     this.obscureText = false,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: const Color(0xFFF5F5F5), // White Smoke
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: const Color(0xFFC0C0C0)), // Metallic Silver
//       ),
//       child: ListTile(
//         leading: Icon(icon, color: const Color(0xFF0A1F44)), // Midnight Blue
//         title: TextField(
//           controller: controller,
//           obscureText: obscureText,
//           decoration: InputDecoration(
//             border: InputBorder.none,
//             labelText: label,
//           ),
//           style: const TextStyle(color: Color(0xFF0A1F44)), // Midnight Blue
//         ),
//       ),
//     );
//   }
// }

// // class AboutUsSection extends StatelessWidget {
// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       decoration: BoxDecoration(
// //         color: const Color(0xFFF5F5F5), // White Smoke
// //         borderRadius: BorderRadius.circular(10),
// //       ),
// //       padding: const EdgeInsets.all(16),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           const Text(
// //             'About Us',
// //             style: TextStyle(
// //               color: Color(0xFF0A1F44), // Midnight Blue
// //               fontWeight: FontWeight.bold,
// //               fontSize: 18,
// //             ),
// //           ),
// //           const SizedBox(height: 10),
// //           const Text(
// //             'We are dedicated to providing the best car maintenance services. Our mission is to ensure that your vehicle is in top condition, offering a seamless and hassle-free experience.',
// //             style: TextStyle(color: Color(0xFF0A1F44)), // Midnight Blue
// //           ),
// //           const SizedBox(height: 10),
// //           TextButton(
// //             onPressed: () {
// //               // Handle read more action
// //             },
// //             child: const Text(
// //               'Read More',
// //               style: TextStyle(
// //                 color: Color(0xFF007AFF), // Electric Blue
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class OurServicesSection extends StatelessWidget {
// //   final List<Map<String, String>> services = [
// //     {
// //       'title': 'Maintenance',
// //       'description':
// //           'Regular car maintenance to keep your vehicle running smoothly.'
// //     },
// //     {
// //       'title': 'Repair',
// //       'description':
// //           'Professional repair services for any issues your car may have.'
// //     },
// //     {
// //       'title': 'Diagnostics',
// //       'description':
// //           'Advanced diagnostics to identify and solve car problems quickly.'
// //     },
// //   ];

// //   @override
// //   Widget build(BuildContext context) {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: services.map((service) {
// //         return Container(
// //           decoration: BoxDecoration(
// //             color: const Color(0xFFF5F5F5), // White Smoke
// //             borderRadius: BorderRadius.circular(10),
// //           ),
// //           padding: const EdgeInsets.all(16),
// //           margin: const EdgeInsets.only(bottom: 10),
// //           child: Column(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Text(
// //                 service['title']!,
// //                 style: const TextStyle(
// //                   color: Color(0xFF0A1F44), // Midnight Blue
// //                   fontWeight: FontWeight.bold,
// //                   fontSize: 18,
// //                 ),
// //               ),
// //               const SizedBox(height: 10),
// //               Text(
// //                 service['description']!,
// //                 style: const TextStyle(color: Color(0xFF0A1F44)), // Midnight Blue
// //               ),
// //               const SizedBox(height: 10),
// //               TextButton(
// //                 onPressed: () {
// //                   // Handle learn more action
// //                 },
// //                 child: const Text(
// //                   'Learn More',
// //                   style: TextStyle(
// //                     color: Color(0xFF007AFF), // Electric Blue
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           ),
// //         );
// //       }).toList(),
// //     );
// //   }
// // }

// class SaveChangesButton extends StatelessWidget {
//   final VoidCallback onSave;

//   const SaveChangesButton({super.key, required this.onSave});

//   @override
//   Widget build(BuildContext context) {
//     return ElevatedButton(
//       style: ElevatedButton.styleFrom(
//         backgroundColor: Colors.green[100],
//         foregroundColor: const Color(0xFF007AFF), // Electric Blue
//         padding: const EdgeInsets.symmetric(vertical: 15),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(10),
//         ),
//       ),
//       onPressed: onSave,
//       child: const Center(
//         child: Text(
//           'Save Changes',
//           style: TextStyle(
//             color: Colors.black,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//       ),
//     );
//   }
// }

// class CancelButton extends StatelessWidget {
//   final VoidCallback onCancel;

//   const CancelButton({super.key, required this.onCancel});

//   @override
//   Widget build(BuildContext context) {
//     return ElevatedButton(
//       style: ElevatedButton.styleFrom(
//         backgroundColor: Colors.red[100],
//         foregroundColor: const Color(0xFF007AFF), // Electric Blue
//         padding: const EdgeInsets.symmetric(vertical: 15),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(10),
//         ),
//       ),
//       onPressed: onCancel,
//       child: const Center(
//         child: Text(
//           'Cancel',
//           style: TextStyle(
//             color: Colors.black,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//       ),
//     );
//   }
// }
