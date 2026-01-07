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
