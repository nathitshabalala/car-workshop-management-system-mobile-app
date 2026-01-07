// import 'package:app/models/part.dart';

// import 'service.dart';

// class Invoice {
//   final int id;
//   final Service service;
//   final String laborFees;
//   final String tax;
//   final String totalAmount;
//   final String status;
//   final List<Part> partInvoices;

//   Invoice({
//     required this.id,
//     required this.service,
//     required this.laborFees,
//     required this.tax,
//     required this.totalAmount,
//     required this.status,
//     required this.partInvoices,
//   });

//   factory Invoice.fromJson(Map<String, dynamic> json) {
//     var partInvoicesFromJson = json['part_invoices'] as List;
//     List<Part> partInvoicesList = partInvoicesFromJson
//         .map((partInvoice) => Part.fromJson(partInvoice))
//         .toList();

//     return Invoice(
//       id: json['id'],
//       service: Service.fromJson(json['service']),
//       laborFees: json['labor_fees'],
//       tax: json['tax'],
//       totalAmount: json['total_amount'],
//       status: json['status'],
//       partInvoices: partInvoicesList,
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'service': service.toJson(),
//       'labor_fees': laborFees,
//       'tax': tax,
//       'total_amount': totalAmount,
//       'status': status,
//       'part_invoices': partInvoices.map((partInvoice) => partInvoice.toJson()).toList(),
//     };
//   }
// }


class Invoice {
  final int id;
  final Service service;
  final String laborFees;
  final String tax;
  final String totalAmount;
  final String status;
  final List<PartInvoice> partInvoices;

  Invoice({
    required this.id,
    required this.service,
    required this.laborFees,
    required this.tax,
    required this.totalAmount,
    required this.status,
    required this.partInvoices,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      id: json['id'],
      service: Service.fromJson(json['service']),
      laborFees: json['labor_fees'],
      tax: json['tax'],
      totalAmount: json['total_amount'],
      status: json['status'],
      partInvoices: (json['part_invoices'] as List)
          .map((item) => PartInvoice.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'service': service.toJson(),
      'labor_fees': laborFees,
      'tax': tax,
      'total_amount': totalAmount,
      'status': status,
      'part_invoices': partInvoices.map((item) => item.toJson()).toList(),
    };
  }
}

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

class Car {
  final int id;
  final CustomerDetails customerDetails;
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
      customerDetails: CustomerDetails.fromJson(json['customer_details']),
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

class CustomerDetails {
  final User user;

  CustomerDetails({required this.user});

  factory CustomerDetails.fromJson(Map<String, dynamic> json) {
    return CustomerDetails(
      user: User.fromJson(json['user']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
    };
  }
}

class User {
  final int id;
  final String name;
  final String surname;
  final String phone;
  final String email;
  final String streetAddress;
  final String city;
  final String postalCode;
  final String role;
  final bool isActive;
  final String createdAt;

  User({
    required this.id,
    required this.name,
    required this.surname,
    required this.phone,
    required this.email,
    required this.streetAddress,
    required this.city,
    required this.postalCode,
    required this.role,
    required this.isActive,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      surname: json['surname'],
      phone: json['phone'],
      email: json['email'],
      streetAddress: json['street_address'],
      city: json['city'],
      postalCode: json['postal_code'],
      role: json['role'],
      isActive: json['is_active'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'surname': surname,
      'phone': phone,
      'email': email,
      'street_address': streetAddress,
      'city': city,
      'postal_code': postalCode,
      'role': role,
      'is_active': isActive,
      'created_at': createdAt,
    };
  }
}

class PredefinedCar {
  final int id;
  final String make;
  final String model;
  final int year;
  final String image;

  PredefinedCar({
    required this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.image,
  });

  factory PredefinedCar.fromJson(Map<String, dynamic> json) {
    return PredefinedCar(
      id: json['id'],
      make: json['make'],
      model: json['model'],
      year: json['year'],
      image: json['image'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'make': make,
      'model': model,
      'year': year,
      'image': image,
    };
  }
}

class ServiceType {
  final int id;
  final String name;
  final String description;
  final List<PredefinedTask> predefinedTasks;
  final List<PredefinedPart> predefinedParts;
  final String labourCost;

  ServiceType({
    required this.id,
    required this.name,
    required this.description,
    required this.predefinedTasks,
    required this.predefinedParts,
    required this.labourCost,
  });

  factory ServiceType.fromJson(Map<String, dynamic> json) {
    return ServiceType(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      predefinedTasks: (json['predefined_tasks'] as List)
          .map((item) => PredefinedTask.fromJson(item))
          .toList(),
      predefinedParts: (json['predefined_parts'] as List)
          .map((item) => PredefinedPart.fromJson(item))
          .toList(),
      labourCost: json['labour_cost'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'predefined_tasks': predefinedTasks.map((item) => item.toJson()).toList(),
      'predefined_parts': predefinedParts.map((item) => item.toJson()).toList(),
      'labour_cost': labourCost,
    };
  }
}

class PredefinedTask {
  final int id;
  final String description;

  PredefinedTask({required this.id, required this.description});

  factory PredefinedTask.fromJson(Map<String, dynamic> json) {
    return PredefinedTask(
      id: json['id'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
    };
  }
}

class PredefinedPart {
  final int id;
  final String name;
  final String description;

  PredefinedPart({
    required this.id,
    required this.name,
    required this.description,
  });

  factory PredefinedPart.fromJson(Map<String, dynamic> json) {
    return PredefinedPart(
      id: json['id'],
      name: json['name'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
    };
  }
}

class PartInvoice {
  final int id;
  final Part part;
  final int quantity;
  final String price;

  PartInvoice({
    required this.id,
    required this.part,
    required this.quantity,
    required this.price,
  });

  factory PartInvoice.fromJson(Map<String, dynamic> json) {
    return PartInvoice(
      id: json['id'],
      part: Part.fromJson(json['part']),
      quantity: json['quantity'],
      price: json['price'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'part': part.toJson(),
      'quantity': quantity,
      'price': price,
    };
  }
}

class Part {
  final int id;
  final int predefinedPart;
  final String predefinedPartName;
  final String predefinedPartDescription;
  final String price;

   Part({
    required this.id,
    required this.predefinedPart,
    required this.predefinedPartName,
    required this.predefinedPartDescription,
    required this.price,
  });

  factory Part.fromJson(Map<String, dynamic> json) {
    return Part(
      id: json['id'],
      predefinedPart: json['predefined_part'],
      predefinedPartName: json['predefined_part_name'],
      predefinedPartDescription: json['predefined_part_description'],
      price: json['price'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'predefined_part': predefinedPart,
      'predefined_part_name': predefinedPartName,
      'predefined_part_description': predefinedPartDescription,
      'price': price,
    };
  }
}