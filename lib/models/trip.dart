class Trip {
  String? id;
  String title;
  String destination;
  DateTime startDate;
  DateTime endDate;
  double price;
  String description;

  Trip({
    this.id,
    required this.title,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.price,
    required this.description,
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    final idVal = json['_id'] ?? json['id'];
    return Trip(
      id: idVal?.toString(),
      title: (json['title'] ?? '') as String,
      destination: (json['destination'] ?? '') as String,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      price: (json['price'] is num)
          ? (json['price'] as num).toDouble()
          : double.parse(json['price'].toString()),
      description: (json['description'] ?? '') as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'destination': destination,
      'startDate': startDate.toUtc().toIso8601String(),
      'endDate': endDate.toUtc().toIso8601String(),
      'price': price,
      'description': description,
    };
  }

  Trip copyWith({
    String? id,
    String? title,
    String? destination,
    DateTime? startDate,
    DateTime? endDate,
    double? price,
    String? description,
  }) {
    return Trip(
      id: id ?? this.id,
      title: title ?? this.title,
      destination: destination ?? this.destination,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      price: price ?? this.price,
      description: description ?? this.description,
    );
  }
}
