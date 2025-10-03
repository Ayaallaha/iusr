class User {
  final int? id;
  final String name;
  final String phone;
  final String email;
  final String password;
  final String dob;

  User({
    this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.password,
    required this.dob,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      email: json['email'],
      password: json['password'],
      dob: json['dob'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'password': password,
      'dob': dob,
    };
  }
}