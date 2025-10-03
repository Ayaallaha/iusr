class Doctor {
  final int id;
  final String name;
  final String specialty;
  final String workingHours;
  final double rating;

  Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.workingHours,
    required this.rating,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: json['id'],
      name: json['name'],
      specialty: json['specialty'],
      workingHours: json['working_hours'],
      rating: json['rating'].toDouble(),
    );
  }
}