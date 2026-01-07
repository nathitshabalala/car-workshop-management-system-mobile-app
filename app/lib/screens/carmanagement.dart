import 'dart:convert';
import 'package:app/screens/home.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class CarManagementScreen extends StatefulWidget {
  final int userId;

  const CarManagementScreen({super.key, required this.userId});

  @override
  _CarManagementScreenState createState() => _CarManagementScreenState();
}

class _CarManagementScreenState extends State<CarManagementScreen> {
  List<Map<String, dynamic>> cars = [];

  @override
  void initState() {
    super.initState();
    _fetchCars();
  }

  Future<void> _fetchCars() async {
    final response = await http.get(Uri.parse(
        'http://192.168.109.100:8000/api/cars/users/${widget.userId}/cars/'));

    if (response.statusCode == 200) {
      setState(() {
        cars = List<Map<String, dynamic>>.from(
            jsonDecode(response.body)
            .map((car) => {
                  'id': car['id'],
                  'make': car['predefined_car']['make'],
                  'model': car['predefined_car']['model'],
                  'year': car['predefined_car']['year'],
                  'image':
                      'http://192.168.109.100:8000${car['predefined_car']['image']}', // Add base URL for the image
                  'regNo': car['reg_no'],
                  'isDefault': car['is_default'],
                  'isAvailable': car['is_available'],
                }));
      });
    } else {
      // Handle error
      print('Failed to load cars: ${response.statusCode}');
    }
  }

  Future<void> setDefaultCar(int index) async {
    final car = cars[index];
    final response = await http.patch(
      Uri.parse(
          'http://192.168.109.100:8000/api/cars/user/${widget.userId}/cars/${car['id']}/set-default/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'customer_id': widget.userId,
        'predefined_car_id': car['id'],
        'reg_no': car['regNo'],
        'is_default': true,
        'is_available': car['isAvailable'],
      }),
    );

    if (response.statusCode == 200) {
      setState(() {
        for (int i = 0; i < cars.length; i++) {
          cars[i]['isDefault'] = i == index;
        }
      });
    } else {
      // Handle error
      print('Failed to set default car: ${response.statusCode}');
    }
  }

  Future<void> addCar(Map<String, dynamic> newCar) async {
    final response = await http.post(
      Uri.parse('http://192.168.109.100:8000/api/cars/register/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(newCar),
    );

    if (response.statusCode == 201) {
      await _fetchCars();
    } else {
      // Handle error
      print('Failed to add car: ${response.statusCode}');
    }
  }

  Future<void> removeCar(int index) async {
    final car = cars[index];
    final response = await http.delete(
      Uri.parse(
          'http://192.168.109.100:8000/api/cars/user/${widget.userId}/cars/${car['id']}/'),
    );

    if (response.statusCode == 204) {
      setState(() {
        cars.removeAt(index);
      });
    } else {
      // Handle error
      print('Failed to remove car: ${response.statusCode}');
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
          'Car Management',
          style: TextStyle(
            color: Color(0xFFF5F5F5), // White Smoke
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: Colors.red[900],
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => HomePage(userId: widget.userId),
              ),
            );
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
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: cars.isEmpty
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                      child: Text('No cars found',
                          style: TextStyle(color: Colors.white))),
                  const SizedBox(height: 20),
                  AddCarButton(
                    onAddCar: (newCar) => addCar(newCar),
                    userId: widget.userId, // Pass userId here
                  ),
                  const SizedBox(height: 20),
                ],
              )
            : ListView(
                children: [
                  ...cars.map((car) {
                    int index = cars.indexOf(car);
                    return CarCard(
                      car: car,
                      isDefault: car['isDefault'],
                      onSetDefault: () => setDefaultCar(index),
                      onRemove: () => removeCar(index),
                    );
                  }),
                  const SizedBox(height: 20),
                  AddCarButton(
                    onAddCar: (newCar) => addCar(newCar),
                    userId: widget.userId, // Pass userId here
                  ),
                ],
              ),
      ),
   
    );
  }
}

class CarCard extends StatelessWidget {
  final Map<String, dynamic> car;
  final bool isDefault;
  final VoidCallback onSetDefault;
  final VoidCallback onRemove;

  const CarCard({super.key, 
    required this.car,
    required this.isDefault,
    required this.onSetDefault,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFFF5F5F5), // White Smoke
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: car['image'].startsWith('http')
            ? Image.network(car['image'], width: 60, height: 60)
            : Image.asset(car['image'], width: 60, height: 60),
        title: Text(
          '${car['make']} ${car['model']} (${car['year']})',
          style: const TextStyle(
            color: Color(0xFF0A1F44), // Midnight Blue
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          'Reg No: ${car['regNo']}',
          style: const TextStyle(color: Color(0xFF0A1F44)), // Midnight Blue
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isDefault)
              const Icon(
                Icons.star,
                color: Color(0xFF007AFF), // Electric Blue
              ),
            IconButton(
              icon: const Icon(Icons.star_border),
              color: const Color(0xFF007AFF), // Electric Blue
              onPressed: onSetDefault,
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              color: Colors.red,
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}

class AddCarButton extends StatelessWidget {
  final Function(Map<String, dynamic>) onAddCar;
  final int userId;

  const AddCarButton({super.key, required this.onAddCar, required this.userId});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        foregroundColor: const Color(0xFF151C24), // Electric Blue
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      onPressed: () {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AddCarDialog(
                onAddCar: onAddCar, userId: userId); // Pass userId here
          },
        );
      },
      child: const Text(
        'Add New Car',
        style: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class AddCarDialog extends StatefulWidget {
  final Function(Map<String, dynamic>) onAddCar;
  final int userId;

  const AddCarDialog({super.key, required this.onAddCar, required this.userId});

  @override
  _AddCarDialogState createState() => _AddCarDialogState();
}

class _AddCarDialogState extends State<AddCarDialog> {
  final TextEditingController _regNoController = TextEditingController();
  late int _carId;
  List<String> _makes = [];
  List<String> _models = [];
  List<Map<String, dynamic>> _years = [];

  String? _selectedMake;
  String? _selectedModel;
  Map<String, dynamic>? _selectedYear;

  @override
  void initState() {
    super.initState();
    _fetchMakes();
  }

  Future<void> _addCar() async {
    if (_selectedMake != null &&
        _selectedModel != null &&
        _selectedYear != null) {
      final isOnlyCar = await _isOnlyCar();

      Map<String, dynamic> newCar = {
        'customer_id': widget.userId,
        'predefined_car_id': _selectedYear!['id'],
        'reg_no': _regNoController.text,
        'is_default': isOnlyCar,
        'is_available': true,
      };
      print('Failed to add car. Status code: ${jsonEncode(newCar)}');

      try {
        final response = await http.post(
          Uri.parse('http://192.168.109.100:8000/api/cars/register/'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(newCar),
        );

        if (response.statusCode == 201) {
          widget.onAddCar(newCar) ;
          final Map<String, dynamic> responseData = jsonDecode(response.body);
           setState(() {
           _carId = responseData['id'];
           _addCarHealth();
          });
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Car Added Successfully')),
          );
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => HomePage(
                      userId: widget.userId,
                    )),
          );
        } else {
          print('Failed to add car. Status code: ${response.statusCode}');
          print('Response body: ${response.body}');
          // Show error to user
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Failed to add car. Please try again.')),
          );
        }
      } catch (e) {
        print('Error adding car: $e');
        // Show error to user
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred. Please try again.')),
        );
      }
    } else {
      // Handle validation error
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select make, model, and year')),
      );
    }
  }

  Future<bool> _isOnlyCar() async {
    try {
      final response = await http.get(
        Uri.parse(
            'http://192.168.109.100:8000/api/cars/users/${widget.userId}/cars/'),
      );

      if (response.statusCode == 200) {
        List<dynamic> cars = jsonDecode(response.body);
        return cars.isEmpty;
      } else {
        print('Failed to check cars. Status code: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error checking cars: $e');
      return false;
    }
  }

  Future<void> _fetchMakes() async {
    final response =
        await http.get(Uri.parse('http://192.168.109.100:8000/api/cars/makes/'));

    if (response.statusCode == 200) {
      setState(() {
        _makes = List<String>.from(jsonDecode(response.body));
      });
    } else {
      // Handle error
      print('Failed to load makes');
    }
  }

  Future<void> _fetchModels(String make) async {
    final response = await http.get(
        Uri.parse('http://192.168.109.100:8000/api/cars/makes/$make/models/'));

    if (response.statusCode == 200) {
      setState(() {
        _models = List<String>.from(jsonDecode(response.body));
        _selectedModel = null; // Reset model selection
        _selectedYear = null; // Reset year selection
        _years.clear(); // Clear previous years
      });
    } else {
      // Handle error
      print('Failed to load models');
    }
  }

  Future<void> _fetchYears(String make, String model) async {
    final response = await http.get(Uri.parse(
        'http://192.168.109.100:8000/api/cars/makes/$make/models/$model/years/'));

    if (response.statusCode == 200) {
      setState(() {
        _years = List<Map<String, dynamic>>.from(jsonDecode(response.body));
        _selectedYear = null; // Reset year selection
      });
    } else {
      // Handle error
      print('Failed to load years');
    }
  }

  //Add Car Health Table
  Future<void> _addCarHealth() async {
    Map<String, dynamic> newCarHealth = {
      'car': _carId,
      'odometer': 1,
      'battery': 1,
      'tires': 1,
      'oilLevel': 1,
      'brakePads': 1,
      'airFilter': 1,
      'last_updated': DateTime.now().toString(),
    };
    print('Failed to add car. Status code: ${jsonEncode(newCarHealth)}');

    try {
      final response = await http.post(
        Uri.parse('http://192.168.109.100:8000/api/carhealth/create/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(newCarHealth),
      );

      if (response.statusCode == 201) {
        widget.onAddCar(newCarHealth);
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Car Health Added Successfully')),
        );
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => HomePage(
                    userId: widget.userId,
                  )),
        );
      } else {
        print('Failed to add car health. Status code: ${response.statusCode}');
        print('Response body: ${response.body}');
        // Show error to user
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Failed to add car. Please try again.')),
        );
      }
    } catch (e) {
      print('Error adding car: $e');
      // Show error to user
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred. Please try again.')),
      );
    }
    }


  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: 'Make',
                border: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Color(0xFFC0C0C0), // Metallic Silver
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              value: _selectedMake,
              items: _makes.map((make) {
                return DropdownMenuItem<String>(
                  value: make,
                  child: Text(make),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedMake = value;
                });
                if (value != null) _fetchModels(value);
              },
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: 'Model',
                border: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Color(0xFFC0C0C0), // Metallic Silver
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              value: _selectedModel,
              items: _models.map((model) {
                return DropdownMenuItem<String>(
                  value: model,
                  child: Text(model),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedModel = value;
                });
                if (value != null && _selectedMake != null) {
                  _fetchYears(_selectedMake!, value);
                }
              },
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<Map<String, dynamic>>(
              decoration: InputDecoration(
                labelText: 'Year',
                border: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Color(0xFFC0C0C0), // Metallic Silver
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              value: _selectedYear,
              items: _years.map((year) {
                return DropdownMenuItem<Map<String, dynamic>>(
                  value: year,
                  child: Text(year['year'].toString()),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedYear = value;
                });
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _regNoController,
              decoration: InputDecoration(
                hintText: 'Registration Number',
                border: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Color(0xFFC0C0C0), // Metallic Silver
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    foregroundColor: const Color(0xFF151C24), // Electric Blue
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: _addCar,
                  child: const Text(
                    'Add',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
