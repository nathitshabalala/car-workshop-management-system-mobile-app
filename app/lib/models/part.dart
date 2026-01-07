class Part {
  final int id;
  final String name;
  final String description;
  final String quantity;
  final String price;

  Part({
    required this.id,
    required this.name,
    required this.description,
    required this.quantity,
    required this.price,
  });

  factory Part.fromJson(Map<String, dynamic> json) {
    return Part(
      id: json['id'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      quantity: json['quantity'] ?? '',
      price: json['price'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'quantity': quantity,
      'price': price,
    };
  }
}
