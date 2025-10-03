class Appointment {
  final int? id;
  final String doctorName;
  final String specialty;
  final String time;
  final String date;
  final String patientName;
  final String phone;
  final int? userId;

  Appointment({
    this.id,
    required this.doctorName,
    required this.specialty,
    required this.time,
    required this.date,
    required this.patientName,
    required this.phone,
    this.userId,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'],
      doctorName: json['doctor_name'],
      specialty: json['specialty'],
      time: json['time'],
      date: json['date'],
      patientName: json['patient_name'],
      phone: json['phone'],
      userId: json['user_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'doctor_name': doctorName,
      'specialty': specialty,
      'time': time,
      'date': date,
      'patient_name': patientName,
      'phone': phone,
      'user_id': userId,
    };
  }
}