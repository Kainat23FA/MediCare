class Doctor {
  final String id;
  final String name;
  final String specialty;
  final String imageUrl;
  final List<String> availableDays;
  final int maxSlotsPerDay;

  Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.imageUrl,
    required this.availableDays,
    required this.maxSlotsPerDay,
  });

  factory Doctor.fromMap(String id, Map<String, dynamic> data) {
    return Doctor(
      id: id,
      name: data['name'] ?? '',
      specialty: data['specialty'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      availableDays: List<String>.from(data['availableDays'] ?? []),
      maxSlotsPerDay: (data['maxSlotsPerDay'] as num?)?.toInt() ?? 0,
    );
  }
}