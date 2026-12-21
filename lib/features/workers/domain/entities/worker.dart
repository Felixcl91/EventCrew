class Worker {
  final int id;
  final String firstName;
  final String lastName;
  final String phone;
  final String? email;
  final String? specialty;
  final String? notes;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Worker({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.email,
    this.specialty,
    this.notes,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstName $lastName';
}
