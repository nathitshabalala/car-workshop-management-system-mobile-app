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
  final DateTime createdAt;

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
      createdAt: DateTime.parse(json['created_at']),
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
      'created_at': createdAt.toIso8601String(),
    };
  }
}
