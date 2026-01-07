import 'dart:io';

import 'package:app/screens/mechanictasks.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;


// ignore: must_be_immutable
class TaskProgressPage extends StatefulWidget {
  int taskId;
  int mechanicId;
  List<Map<String, dynamic>> tasks;
  TaskProgressPage({super.key, required this.taskId,required this.mechanicId, required this.tasks});
  @override
  _TaskProgressPageState createState() => _TaskProgressPageState();
}

class _TaskProgressPageState extends State<TaskProgressPage> {
  List<bool> _isSelected = [true, false];
  List<File>? _selectedImages = [];
  final TextEditingController _reportController = TextEditingController();

  // Image picker function
  Future<void> _pickImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImages!.add(File(pickedFile.path));
      });
    }
  }

  @override
  void dispose() {
    _reportController.dispose();
    super.dispose();
  }

  Future<void> updateTaskStatus(int taskId) async {
    final url = Uri.parse('http://192.168.109.100:8000/api/tasks/$taskId/status/');
    try {
      final response = await http.patch(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'status': 'Completed'}),
      );
      if (response.statusCode == 200) {
        setState(() {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TaskManagementScreen(
                mechanicId: widget.mechanicId,
              ),
            ),
          );
          widget.tasks =
              widget.tasks.where((task) => task['id'] != taskId).toList();
        });
      } else {
        throw Exception('Failed to update task status');
      }
    } catch (error) {
      print('Error updating task status: $error');
    }
  }

Future<void> createTaskReport(int taskId, String comments) async {
  final uri = Uri.parse('http://192.168.109.100:8000/api/taskreport/task-reports/');
  final request = http.MultipartRequest('POST', uri);
  
  request.fields['task'] = taskId.toString();
  request.fields['Comments'] = comments;
  request.fields['status'] = 'false';

  // Add the image file to the request only if one is selected
  if (_selectedImages != null && _selectedImages!.isNotEmpty) {
    File image = _selectedImages!.first;
    List<int> imageBytes = await image.readAsBytes();
    print('Image size in bytes: ${imageBytes.length}');
    
    request.files.add(
      http.MultipartFile.fromBytes(
        'Images',  // Match this exactly with Django serializer field
        imageBytes,
        filename: image.path.split('/').last,
      ),
    );
  }else{
   
  }

  final response = await request.send();

  if (response.statusCode == 201) {
    final responseData = await http.Response.fromStream(response);
    final data = json.decode(responseData.body);
    updateServiceReport(data['task'], data['id']);
  
  } else {
    print('Failed to create task report. Status code: ${response.statusCode}');
  }
}


  
  //Update Service Report
  Future<void> updateServiceReport(int taskId, int taskReportId) async {

    //getting ServiveID
    Map<String, dynamic>? task = widget.tasks.firstWhere(
      (task) => task['id'] == taskId
    );

    int serviceId =  task['service']['id'];

    try {
      final response = await http.get(
        Uri.parse('http://192.168.109.100:8000/api/servicereport/service-reports/by-service/$serviceId/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        int serviceReportId = responseData[0]['id'];
        final requestBody = {
      "task_reports": [taskReportId],
      "last_updated": DateTime.now().toString()
    };
    try {
      final response = await http.patch(
        Uri.parse('http://192.168.109.100:8000/api/servicereport/service-reports/${serviceReportId}/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        jsonDecode(response.body);
      } else {
        print('Failed to update service report. Please try again.');
      }
    } catch (e) {
      print('$e An error occurred. Please try again.');
    }

      } else {
        print('Failed to update service report. Please try again.');
      }
    } catch (e) {
      print('$e An error occurred. Please try again.');
    }

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1F44),
      appBar: AppBar(
        title: const Text(
          'Task Status & Report',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF0A1F44),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               const SizedBox(height: 10),
              Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              'Task Status',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ToggleButtons(
              isSelected: _isSelected,
              onPressed: (int index) {
                setState(() {
                  for (int i = 0; i < _isSelected.length; i++) {
                    _isSelected[i] = i == index;
                  }
                  //Task Status
                  if (index == 0) {
                  } else if (index == 1) {
                    updateTaskStatus(widget.taskId);
                  }
                });
              },
              borderRadius: BorderRadius.circular(8),
              selectedBorderColor: Colors.blue,
              selectedColor: Colors.white,
              fillColor: Colors.blueAccent,
              color: Colors.black,
              children: const <Widget>[
                 Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.0),
                  child: Text('Pending', style: TextStyle(color: Colors.red),),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.0),
                  child: Text('Complete', style: TextStyle(color: Colors.green)),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            ],),
            ),
              const SizedBox(height: 20),
              const Text('Update Report',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              TextField(
                controller: _reportController,
                maxLines: 3,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Enter service report details',
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              const Text('Attach Images',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                children: [
                  for (var image in _selectedImages!)
                    Image.file(
                      image,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    ),
                  IconButton(
                    icon: const Icon(color: Colors.white, Icons.add_a_photo),
                    onPressed: _pickImage,
                  ),
                ],
              ),

              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    createTaskReport(widget.taskId, _reportController.text);
                    //show Pop up
                    _showErrorDialog(context, "Task Report updated to Service Report");

                  },
                  style:
                      ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  child: const Text('Update Report'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _showErrorDialog(BuildContext context, String message) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Report Update'),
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
