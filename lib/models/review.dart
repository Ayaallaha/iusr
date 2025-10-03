class Review {
  final int? id;
  final String doctorName;
  final String date;
  final String time;
  final int? userId;

  Review({
    this.id,
    required this.doctorName,
    required this.date,
    required this.time,
    this.userId,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'],
      doctorName: json['doctor_name'],
      date: json['date'],
      time: json['time'],
      userId: json['user_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'doctor_name': doctorName,
      'date': date,
      'time': time,
      'user_id': userId,
    };
  }
}