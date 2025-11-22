class Contact {
  final int? id;
  final int ownerId;
  final String name;
  final String phone;
  final String? email;
  final String? address;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  Contact({
    this.id,
    required this.ownerId,
    required this.name,
    required this.phone,
    this.email,
    this.address,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Contact.fromMap(Map<String, dynamic> map) => Contact(
        id: map['id'] as int?,
        ownerId: map['ownerId'],
        name: map['name'] ?? '',
        phone: map['phone'] ?? '',
        email: map['email'],
        address: map['address'],
        notes: map['notes'],
        createdAt: map['createdAt'] ?? '',
        updatedAt: map['updatedAt'] ?? '',
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'ownerId': ownerId,
        'name': name,
        'phone': phone,
        'email': email,
        'address': address,
        'notes': notes,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };
}
