class PredefinedCar {
  final int id;
  final String make;
  final String model;
  final String image;
  final int year;

  PredefinedCar({
    required this.id,
    required this.make,
    required this.model,
    required this.image,
    required this.year,
  });

  factory PredefinedCar.fromJson(Map<String, dynamic> json) {
    return PredefinedCar(
      id: json['id'],
      make: json['make'],
      model: json['model'],
      image: json['image'],
      year: json['year'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'make': make,
      'model': model,
      'image': image,
      'year': year,
    };
  }
}
