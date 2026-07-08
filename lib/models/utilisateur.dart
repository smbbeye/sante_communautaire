/// Rôle de l'utilisateur dans l'application.
enum RoleUtilisateur { patient, agentSante, famille }

RoleUtilisateur roleFromString(String value) {
  return RoleUtilisateur.values.firstWhere(
    (r) => r.name == value,
    orElse: () => RoleUtilisateur.patient,
  );
}

/// Classe métier représentant un utilisateur (patient, agent de santé ou
/// membre d'une famille) de l'application.
class Utilisateur {
  final int? id;
  final String nom;
  final int age;
  final String sexe; // 'M' ou 'F'
  final String localisation;
  final RoleUtilisateur role;

  const Utilisateur({
    this.id,
    required this.nom,
    required this.age,
    required this.sexe,
    required this.localisation,
    this.role = RoleUtilisateur.patient,
  });

  Utilisateur copyWith({
    int? id,
    String? nom,
    int? age,
    String? sexe,
    String? localisation,
    RoleUtilisateur? role,
  }) {
    return Utilisateur(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      age: age ?? this.age,
      sexe: sexe ?? this.sexe,
      localisation: localisation ?? this.localisation,
      role: role ?? this.role,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'nom': nom,
      'age': age,
      'sexe': sexe,
      'localisation': localisation,
      'role': role.name,
    };
  }

  factory Utilisateur.fromMap(Map<String, Object?> map) {
    return Utilisateur(
      id: map['id'] as int?,
      nom: map['nom'] as String,
      age: map['age'] as int,
      sexe: map['sexe'] as String,
      localisation: map['localisation'] as String,
      role: roleFromString(map['role'] as String? ?? 'patient'),
    );
  }
}
