import 'dart:convert';
import 'package:app/screens/home.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/CarHealth.dart';
import '../../screens/authentication.dart';
import 'package:http/http.dart' as http;

class CarOdometer extends StatefulWidget {
  final int defaultCarId;
  final int userId;
  final CarHealth carHealth;
  const CarOdometer({
    super.key,
    required this.defaultCarId,
    required this.userId,
    required this.carHealth,
  });
  @override
  _CarOdometerState createState() => _CarOdometerState();
}

class _CarOdometerState extends State<CarOdometer> {
  final TextEditingController odometerController = TextEditingController();

  int? carHealthId;
  int odometer = 0;
  int battery = 0;
  int tires = 0;
  int oilLevel = 0;
  int brakePads = 0;
  int airFilter = 0;
  String lastUpdated = "";
  int odometerDifference = 0;


  int _updateValue(int lastReplacementOdometer, int LifespanKM) {
    
    //Can only reset Values through service request
    if(lastReplacementOdometer==0){
      return 0;
    }
  int currentOdometerReading = int.parse(odometerController.text);

  if(currentOdometerReading>=70000){
    currentOdometerReading = 70000;
  }
  const int initialHealth = 100;
  const double minimumHealth = 0.0;
  
  int lastReplacementOdometer_ = lastReplacementOdometer;

 // 2. Calculate mileage since the last replacement
  int mileageSinceReplacement = currentOdometerReading - lastReplacementOdometer_;

  // 3. If the mileage since replacement is below the lifespan, calculate the health
  if (mileageSinceReplacement < 0) {
    // Handle case where the odometer has wrapped around or there's an error
    return initialHealth;
  }
  // Calculate health based on mileage since replacement
  double healthValue = initialHealth - (mileageSinceReplacement / LifespanKM * (initialHealth - minimumHealth));

  // 4. Clamp the result between minimum and maximum health bounds
  return healthValue.clamp(minimumHealth, initialHealth).toInt();
  }

  void updateHealth() async {
    odometer = widget.carHealth.odometer;
    battery = widget.carHealth.battery;
    tires = widget.carHealth.tires;
    oilLevel = widget.carHealth.oilLevel;
    brakePads = widget.carHealth.brakePads;
    airFilter = widget.carHealth.airFilter;
    lastUpdated = widget.carHealth.lastUpdated.toString();

    int updatedOdometer = int.parse(odometerController.text);
    int updatedBattery = _updateValue(battery*60, 60000); //Battey LifeSpan: 60000
    int updatedTires = _updateValue(tires*60, 60000);//Tire LifeSpan: 60000
    int updatedOilLevel = _updateValue(oilLevel*15, 15000);//Oil Level: 15000
    int updatedBrakePads = _updateValue(brakePads*70, 70000);//Brake Pads LifeSpan: 70000
    int updatedAirFilter = _updateValue(airFilter*20, 20000);//Airfilter LifeSpan: 20000
    DateTime.now().toString();

    setState(() {
      odometer = updatedOdometer;
      battery = updatedBattery;
      tires = updatedTires;
      oilLevel = updatedOilLevel;
      brakePads = updatedBrakePads;
      airFilter = updatedAirFilter;
      lastUpdated = DateTime.now().toString();
    });
  }

  //Update Odometer
  Future<void> updateOdometer() async {
    updateHealth();
    if (widget.defaultCarId != 0) {
      Map<String, dynamic> requestBody = {
        'car': widget.defaultCarId,
        'odometer': odometer,
        'battery': battery,
        'tires': tires,
        'oilLevel': oilLevel,
        'brakePads': brakePads,
        'airFilter': airFilter,
        'last_updated': DateTime.now().toString(),
      };

      if (odometerController.text == widget.carHealth.odometer) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('No changes made'),
        ));
        return;
      }

      final response = await http.patch(
        Uri.parse(
            'http://192.168.109.100:8000/api/carhealth/edit/${widget.carHealth.id}/'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        print("Updated Health: ${response.body} ");
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Failed to save changes'),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFF5F5F5), // White Smoke
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Update your car odometer',
              style: TextStyle(
                color: Color(0xFF0A1F44), // Midnight Blue
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Distance: ${widget.carHealth.odometer} Km',
              style: const TextStyle(color: Color(0xFF0A1F44)), // Midnight Blue
            ),
            Text(
              'Last Updated: ${DateFormat('yyyy-MM-dd').format(widget.carHealth.lastUpdated).toString()}',
              style: const TextStyle(color: Color(0xFF0A1F44)), // Midnight Blue
            ),
            const SizedBox(height: 10),
            const Divider(color: Color(0xFF0A1F44)), // Midnight Blue
            const SizedBox(height: 10),
            InputField(
              controller: odometerController,
              hintText: '${widget.carHealth.odometer}  km',
              icon: Icons.speed_outlined,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[200],
                    foregroundColor: const Color(0xFF151C24), // Electric Blue
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    updateOdometer();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HomePage(
                          userId: widget.userId,
                        ),
                      ),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Changes saved successfully!'),
                    ));
                  },
                  child: Text(
                    'Save',
                    style: TextStyle(
                      color: Colors.green[900],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[200],
                    foregroundColor: const Color(0xFF151C24), // Electric Blue
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: Colors.red[900],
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
