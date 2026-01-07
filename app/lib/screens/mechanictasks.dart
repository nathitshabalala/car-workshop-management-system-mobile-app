import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'authentication.dart';
import 'task.dart';

class TaskManagementScreen extends StatefulWidget {
  final int mechanicId;

  const TaskManagementScreen({super.key, required this.mechanicId});

  @override
  _TaskManagementScreenState createState() => _TaskManagementScreenState();
}

class _TaskManagementScreenState extends State<TaskManagementScreen> {
  List<Map<String, dynamic>> tasks = [];
  bool isLoading = true;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    fetchTasks();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    switch (index) {
      case 0:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TaskManagementScreen(
              mechanicId: widget.mechanicId,
            ),
          ),
        );
        break;
      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                MechProfileManagementScreen(userId: widget.mechanicId),
          ),
        );
    break;
    }
  }

  Future<void> fetchTasks() async {
    final url = Uri.parse(
        'http://192.168.109.100:8000/api/tasks/mechanic/${widget.mechanicId}/');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        setState(() {
          tasks = List<Map<String, dynamic>>.from(json.decode(response.body))
              .where((task) => task['status'] == 'Pending')
              .toList();
          isLoading = false;
        });
      } else {
        isLoading = true;
        throw Exception('Failed to load tasks');
      }
    } catch (error) {
      setState(() {
        isLoading = true;
      });
      print('Error fetching tasks: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1F44), // Midnight Blue
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Manage your tasks',
          style: TextStyle(
            color: Color(0xFFF5F5F5), // White Smoke
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            color: const Color(0xFFC0C0C0), // Metallic Silver
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      MechProfileManagementScreen(userId: widget.mechanicId),
                ),
              );
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : tasks.isEmpty
              ? const Center(
                  child: Text(
                    'No pending tasks available',
                    style: TextStyle(color: Color(0xFFF5F5F5)), // White Smoke
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ListView(
                    children: tasks.map((task) {
                      int index = tasks.indexOf(task);
                      return TaskCard(
                        task: task,
                        tasks: tasks,
                        taskIndex: index,
                        
                      );
                    }).toList(),
                  ),
                ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF0A1F44),
        selectedItemColor: const Color(0xFF007AFF), // Electric Blue
        unselectedItemColor: Colors.red[900],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped, // Metallic Silver
        items: const [

          BottomNavigationBarItem(
            icon: Icon(Icons.task),
            label: 'Tasks',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class TaskCard extends StatelessWidget {
  final Map<String, dynamic> task;
  final List<Map<String, dynamic>> tasks;
  final int taskIndex;
  const TaskCard({
    super.key,
    required this.task,
    required this.tasks,
    required this.taskIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFFF5F5F5), // White Smoke
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              task['description'],
              style: const TextStyle(
                color: Color(0xFF0A1F44), // Midnight Blue
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Status: ${task['status']}',
                  style: const TextStyle(
                    color: Color(0xFF0A1F44), // Midnight Blue
                    fontSize: 12,
                  ),
                ),
                
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber, // Electric Blue
                    foregroundColor: const Color(0xFF007AFF), // Electric Blue
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: (){
                    Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      TaskProgressPage(taskId: task['id'],tasks: tasks, mechanicId: task['assigned_to']['user']['id'],),
                ),
              );},
                  child: const Text(
                    'Update Report',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(color: Color(0xFF0A1F44)), // Midnight Blue
            TaskDetailsView(task: task),
          ],
        ),
      ),
    );
  }
}


// ignore: must_be_immutable
class TaskDetailsView extends StatefulWidget {
  Map<String, dynamic> task;
  TaskDetailsView({super.key,required this.task});
  @override
  _TaskDetailsViewState createState() => _TaskDetailsViewState();
}

class _TaskDetailsViewState extends State<TaskDetailsView> {

 
  Future<void> updateTaskStatus( BuildContext context, int taskId) async {
    final url = Uri.parse('http://192.168.109.100:8000/api/tasks/$taskId/status/');
    try {
      final response = await http.patch(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'status': 'Completed'}),
      );
      if (response.statusCode == 200) {
       _showErrorDialog(context, "Task Completed");   

       setState(() {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TaskManagementScreen(
                mechanicId: widget.task['assigned_to']['user']['id'],
              ),
            ),
          );
        });

      } else {
        throw Exception('Failed to update task status');
      }
    } catch (error) {
      print('Error updating task status: $error');
    }
  }

  void _showErrorDialog(BuildContext context, String message) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Task Complete'),
        content: Text(message),
        actions: <Widget>[
          TextButton(
            child: const Text('OK'),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      );
    },
  );
}


  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: const Text(
        'Task Details',
        style: TextStyle(
          color: Color(0xFF0A1F44), // Midnight Blue
          fontWeight: FontWeight.bold,
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Service: ${widget.task['service']['service_type']['name']}',
                style:
                    const TextStyle(color: Color(0xFF0A1F44)),
              ),
              Text(
                'Car: ${widget.task['service']['car']['predefined_car']['make']}, ${widget.task['service']['car']['predefined_car']['model']}',
                style:
                    const TextStyle(color: Color(0xFF0A1F44)),
              ),
              Text(
                'Registration: ${widget.task['service']['car']['reg_no']}',
                style:
                    const TextStyle(color: Color(0xFF0A1F44)), 
              ),
              Text(
                'Assigned to: ${widget.task['assigned_to']['user']['name']} ${widget.task['assigned_to']['user']['surname']}',
                style:
                    const TextStyle(color: Color(0xFF0A1F44)), 
              ),
              Text(
                'Date: ${widget.task['service']['date']}',
                style:
                    const TextStyle(color: Color(0xFF0A1F44)), 
              ),

              SizedBox(height: 20,),
              ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[900], // Electric Blue
                    foregroundColor: const Color(0xFF007AFF), // Electric Blue
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: (){
                  updateTaskStatus(context, widget.task['id']);
                  },
                  child: const Text(
                    'Complete Task',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class MechProfileManagementScreen extends StatefulWidget {
  final int userId;

  const MechProfileManagementScreen({super.key, required this.userId});

  @override
  _MechProfileManagementScreenState createState() =>
      _MechProfileManagementScreenState();
}

class _MechProfileManagementScreenState
    extends State<MechProfileManagementScreen> {
  String name = "John Doe";
  String surname = "";
  String email = "johndoe@example.com";
  String phoneNumber = "+1234567890";
  String streetAddress = "";
  String city = "";
  String postalCode = "";
  String password = "••••••••";
  bool isLoading = true;
  bool isAvailable = true;
  int currentWorkload = 0;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    try {
      final response = await http.get(
        Uri.parse('http://192.168.109.100:8000/api/users/mechanic/${widget.userId}/'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          name = data['user']['name'];
          surname = data['user']['surname'];
          email = data['user']['email'];
          phoneNumber = data['user']['phone'];
          streetAddress = data['user']['street_address'];
          city = data['user']['city'];
          postalCode = data['user']['postal_code'];
          isAvailable = data['is_available'];
          currentWorkload = data['current_workload'];
          isLoading = false;
        });
      } else {
        _showError('Failed to load profile');
      }
    } catch (e) {
      _showError('An error occurred while fetching profile');
    }
  }

  Future<void> _saveProfile() async {
    final requestBody = {
      "user": {
        "name": name,
        "surname": surname,
        "phone": phoneNumber,
        "email": email,
        "street_address": streetAddress,
        "city": city,
        "postal_code": postalCode
      },
      "password": password,
      "is_available": isAvailable,
      "current_workload": currentWorkload
    };

    try {
      final response = await http.patch(
        Uri.parse('http://127.0.0.1:8000/api/users/mechanic/${widget.userId}/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Changes saved successfully!')),
        );
      } else {
        _showError('Failed to save changes');
      }
    } catch (e) {
      _showError('An error occurred while saving changes');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _onItemTapped(int index) {
    switch (index) {
      case 0:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                TaskManagementScreen(mechanicId: widget.userId),
          ),
        );
        break;
      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                MechProfileManagementScreen(userId: widget.userId),
          ),
        );
        break;
    }
  }

  void editProfilePicture() {
    // Handle profile picture editing
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.red[900],
        backgroundColor: const Color(0xFF0A1F44),
        title: const Text(
          "Update your Profile",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home, size: 35),
            color: Colors.red[900],
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      TaskManagementScreen(mechanicId: widget.userId),
                ),
              );
            },
          ),
        ],
      ),
      backgroundColor: const Color(0xFF0A1F44),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
 DrawerHeader(
              decoration: const BoxDecoration(
                color: Color(0xFF0A1F44),
              ),
              child: Center(
                child: Container(
                  width: 225.0,
                  height: 175.0,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50.0),
                    image: const DecorationImage(
                      image: AssetImage('assets/images/logo.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),

            ListTile(
              leading: const Icon(Icons.contact_mail),
              title: const Text('Contact Us'),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text('About Us'),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip),
              title: const Text('Privacy Policy'),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const AuthenticationScreen()),
                );
              },
            ),
          ],
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView(
                children: [
                  ProfileDetails(
                    name: name,
                    email: email,
                    phoneNumber: phoneNumber,
                    password: password,
                    onEditPicture: editProfilePicture,
                  ),
                  const SizedBox(height: 20),
                  SaveChangesButton(onSave: _saveProfile),
                  const SizedBox(height: 10),
                ],
              ),
            ),
    );
  }
}

class ProfileDetails extends StatelessWidget {
  final String name;
  final String email;
  final String phoneNumber;
  final String password;
  final VoidCallback onEditPicture;

  const ProfileDetails({
    super.key,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.password,
    required this.onEditPicture,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20),
        ProfileField(
          label: 'Name',
          value: name,
          icon: Icons.person,
          onEdit: () {
            // Handle name edit
          },
        ),
        const SizedBox(height: 10),
        ProfileField(
          label: 'Email',
          value: email,
          icon: Icons.email,
          onEdit: () {
            // Handle email edit
          },
        ),
        const SizedBox(height: 10),
        ProfileField(
          label: 'Phone Number',
          value: phoneNumber,
          icon: Icons.phone,
          onEdit: () {
            // Handle phone number edit
          },
        ),
        const SizedBox(height: 10),
        ProfileField(
          label: 'Password',
          value: password,
          icon: Icons.lock,
          onEdit: () {
            // Handle password edit
          },
        ),
      ],
    );
  }
}

class ProfileField extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onEdit;

  const ProfileField({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5), // White Smoke
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFC0C0C0)), // Metallic Silver
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF0A1F44)), // Midnight Blue
        title: Text(value,
            style: const TextStyle(color: Color(0xFF0A1F44))), // Midnight Blue
        trailing: IconButton(
          icon: const Icon(Icons.edit),
          color: const Color(0xFF007AFF), // Electric Blue
          onPressed: onEdit,
        ),
      ),
    );
  }
}

class SaveChangesButton extends StatelessWidget {
  final VoidCallback onSave;

  const SaveChangesButton({super.key, required this.onSave});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        foregroundColor: const Color.fromRGBO(0, 122, 255, 1), // Electric Blue
        backgroundColor: Colors.green[200],
        padding: const EdgeInsets.symmetric(vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      onPressed: onSave,
      child: Center(
        child: Text(
          'Save Changes',
          style: TextStyle(
            color: Colors.green[900],
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class LogoutButton extends StatelessWidget {
  final VoidCallback onLogout;

  const LogoutButton({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        foregroundColor: const Color(0xFFC0C0C0), // Silver Grey
        padding: const EdgeInsets.symmetric(vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      onPressed: onLogout,
      child: const Center(
        child: Text(
          'Logout',
          style: TextStyle(
            color: Color(0xFF0A1F44), // Midnight Blue
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
