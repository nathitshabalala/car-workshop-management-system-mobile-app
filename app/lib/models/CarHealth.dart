class CarHealth {
  final int id;
  final int odometer;
  final int battery;
  final int tires;
  final int oilLevel;
  final int brakePads;
  final int airFilter;
  final DateTime lastUpdated;

  CarHealth({
    required this.id,
    required this.odometer,
    required this.battery,
    required this.tires,
    required this.oilLevel,
    required this.brakePads,
    required this.airFilter,
    required this.lastUpdated,
  });


  factory CarHealth.fromJson(Map<String, dynamic> json) {
    return CarHealth(
      id: json['id'],
      odometer: json['odometer'],
      battery: json['battery'],
      tires: json['tires'],
      oilLevel: json['oilLevel'],
      brakePads: json['brakePads'],
      airFilter: json['airFilter'],
      lastUpdated: DateTime.parse(json['last_updated']),
    );
  }


  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'odometer': odometer,
      'battery': battery,
      'tires': tires,
      'oilLevel': oilLevel,
      'brakePads': brakePads,
      'airFilter': airFilter,
      'last_updated': lastUpdated.toString(),
    };
  }
}
