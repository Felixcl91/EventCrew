class WorkerInput {
  final String firstName;
  final String lastName;
  final String phone;
  final String? email;
  final String? specialty;
  final String? notes;
  final bool isActive;

  const WorkerInput({
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.email,
    this.specialty,
    this.notes,
    this.isActive = true,
  });
}
