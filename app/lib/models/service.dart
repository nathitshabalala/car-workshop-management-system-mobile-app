import 'package:app/models/car.dart';
import 'package:app/models/service_type.dart';

class Service {
  final int id;
  final Car car;
  final ServiceType serviceType;
  final String status;
  final String date;

  Service({
    required this.id,
    required this.car,
    required this.serviceType,
    required this.status,
    required this.date,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'],
      car: Car.fromJson(json['car']),
      serviceType: ServiceType.fromJson(json['service_type']),
      status: json['status'],
      date: json['date'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'car': car.toJson(),
      'service_type': serviceType.toJson(),
      'status': status,
      'date': date,
    };
  }
}
