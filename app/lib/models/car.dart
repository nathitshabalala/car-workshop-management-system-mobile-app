import 'package:app/models/predefined_car.dart';
import 'package:app/models/user.dart';

class Car {
  final int id;
  final User customerDetails;
  final PredefinedCar predefinedCar;
  final String regNo;
  final bool isDefault;
  final bool isAvailable;

  Car({
    required this.id,
    required this.customerDetails,
    required this.predefinedCar,
    required this.regNo,
    required this.isDefault,
    required this.isAvailable,
  });

  factory Car.fromJson(Map<String, dynamic> json) {
    return Car(
      id: json['id'],
      customerDetails: User.fromJson(json['customer_details']['user']),
      predefinedCar: PredefinedCar.fromJson(json['predefined_car']),
      regNo: json['reg_no'],
      isDefault: json['is_default'],
      isAvailable: json['is_available'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_details': customerDetails.toJson(),
      'predefined_car': predefinedCar.toJson(),
      'reg_no': regNo,
      'is_default': isDefault,
      'is_available': isAvailable,
    };
  }
}
