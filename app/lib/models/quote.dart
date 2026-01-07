
// Main Quote class
class Quote {
  final int id;
  final Service service;
  final List<Part> parts;
  final String laborFees;
  final String tax;
  final String status;
  final String totalPrice;

  Quote({
    required this.id,
    required this.service,
    required this.parts,
    required this.laborFees,
    required this.tax,
    required this.status,
    required this.totalPrice,
  });

  factory Quote.fromJson(Map<String, dynamic> json) {
    return Quote(
      id: json['id'],
      service: Service.fromJson(json['service']),
      parts: (json['parts'] as List<dynamic>)
          .map((item) => Part.fromJson(item as Map<String, dynamic>))
          .toList(),
      laborFees: json['labor_fees'],
      tax: json['tax'],
      status: json['status'],
      totalPrice: json['total_price'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'service': service.toJson(),
      'parts': parts.map((part) => part.toJson()).toList(),
      'labor_fees': laborFees,
      'tax': tax,
      'status': status,
      'total_price': totalPrice,
    };
  }
}

// Service class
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

// Car class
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

// CustomerDetails class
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

// User class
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

// PredefinedCar class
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

// ServiceType class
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
      predefinedTasks: (json['predefined_tasks'] as List<dynamic>)
          .map((item) => PredefinedTask.fromJson(item as Map<String, dynamic>))
          .toList(),
      predefinedParts: (json['predefined_parts'] as List<dynamic>)
          .map((item) => PredefinedPart.fromJson(item as Map<String, dynamic>))
          .toList(),
      labourCost: json['labour_cost'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'predefined_tasks': predefinedTasks.map((task) => task.toJson()).toList(),
      'predefined_parts': predefinedParts.map((part) => part.toJson()).toList(),
      'labour_cost': labourCost,
    };
  }
}

// PredefinedTask class
class PredefinedTask {
  final int id;
  final String description;

  PredefinedTask({
    required this.id,
    required this.description,
  });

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

// PredefinedPart class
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

// Define the Part class
class Part {
  final int id;
  final PredefinedPart predefinedPart;
  final int predefinedCar;
  final String price;

  Part({
    required this.id,
    required this.predefinedPart,
    required this.predefinedCar,
    required this.price,
  });

  factory Part.fromJson(Map<String, dynamic> json) {
    return Part(
      id: json['id'],
      predefinedPart: PredefinedPart.fromJson(json['predefined_part']),
      predefinedCar: json['predefined_car'],
      price: json['price'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'predefined_part': predefinedPart.toJson(),
      'predefined_car': predefinedCar,
      'price': price,
    };
  }
}
