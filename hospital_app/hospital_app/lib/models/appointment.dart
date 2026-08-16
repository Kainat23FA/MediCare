class Appointment {
  final String id;
  final String doctorId;
  final String doctorName;
  final String patientName;
  final String patientPhone;
  final String date; // stored as "YYYY-MM-DD"
  final String day;  // e.g. "Monday"

  Appointment({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    required this.patientName,
    required this.patientPhone,
    required this.date,
    required this.day,
  });

  factory Appointment.fromMap(String id, Map<String, dynamic> data) {
    return Appointment(
      id: id,
      doctorId: data['doctorId'] ?? '',
      doctorName: data['doctorName'] ?? '',
      patientName: data['patientName'] ?? '',
      patientPhone: data['patientPhone'] ?? '',
      date: data['date'] ?? '',
      day: data['day'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'doctorId': doctorId,
      'doctorName': doctorName,
      'patientName': patientName,
      'patientPhone': patientPhone,
      'date': date,
      'day': day,
    };
  }
}