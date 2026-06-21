enum UserRole {
  medecin('Médecin'),
  patient('Patient');

  const UserRole(this.label);
  final String label;
}

class AppUser {
  AppUser({
    required this.id,
    required this.nom,
    required this.email,
    required this.role,
    this.patientId,
    this.specialite,
  });

  final String id;
  final String nom;
  final String email;
  final UserRole role;
  final String? patientId;
  final String? specialite;

  Map<String, dynamic> toMap() => {
        'id': id,
        'nom': nom,
        'email': email,
        'role': role.name,
        'patientId': patientId,
        'specialite': specialite,
      };

  factory AppUser.fromMap(Map<dynamic, dynamic> map) => AppUser(
        id: map['id'] as String,
        nom: map['nom'] as String,
        email: map['email'] as String,
        role: UserRole.values.byName(map['role'] as String),
        patientId: map['patientId'] as String?,
        specialite: map['specialite'] as String?,
      );
}
