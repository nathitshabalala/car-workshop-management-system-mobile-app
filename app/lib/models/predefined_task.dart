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
