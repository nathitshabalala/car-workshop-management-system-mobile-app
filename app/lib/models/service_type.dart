import 'package:app/models/predefined_part.dart';
import 'package:app/models/predefined_task.dart';

class ServiceType {
  final int id;
  final String name;
  final String description;
  final List<PredefinedTask> predefinedTasks;
  final List<PredefinedPart> predefinedParts;
  final double labourCost;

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
          .map((i) => PredefinedTask.fromJson(i))
          .toList(),
      predefinedParts: (json['predefined_parts'] as List)
          .map((i) => PredefinedPart.fromJson(i))
          .toList(),
      labourCost: double.parse(json['labour_cost'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'predefined_tasks': predefinedTasks.map((i) => i.toJson()).toList(),
      'predefined_parts': predefinedParts.map((i) => i.toJson()).toList(),
      'labour_cost': labourCost,
    };
  }
}
