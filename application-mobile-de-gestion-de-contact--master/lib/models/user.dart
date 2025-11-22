class User {
  final int? id;
  final String firstName;
  final String lastName;
  final String email;
  final String passwordHash;
  final String dob;
  final String role;

  User({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.passwordHash,
    required this.dob,
    required this.role,
  });

  factory User.fromMap(Map<String, dynamic> map) => User(
        id: map['id'] as int?,
        firstName: map['firstName'] ?? '',
        lastName: map['lastName'] ?? '',
        email: map['email'] ?? '',
        passwordHash: map['passwordHash'] ?? '',
        dob: map['dob'] ?? '',
        role: map['role'] ?? 'user',
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'passwordHash': passwordHash,
        'dob': dob,
        'role': role,
      };
}
