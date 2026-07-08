/// Statut d'un rendez-vous médical.
enum StatutRendezVous { aVenir, termine, annule }

StatutRendezVous statutFromString(String value) {
  return StatutRendezVous.values.firstWhere(
    (s) => s.name == value,
    orElse: () => StatutRendezVous.aVenir,
  );
}

extension StatutRendezVousLabel on StatutRendezVous {
  String get libelle {
    switch (this) {
      case StatutRendezVous.aVenir:
        return 'À venir';
      case StatutRendezVous.termine:
        return 'Terminé';
      case StatutRendezVous.annule:
        return 'Annulé';
    }
  }
}

/// Classe métier représentant un rendez-vous médical.
///
/// Sert aussi de support à l'historique des consultations : un rendez-vous
/// dont le statut est [StatutRendezVous.termine] apparaît dans l'historique,
/// avec ses éventuelles [observations].
class RendezVous {
  final int? id;
  final int centreSanteId;
  final String centreNom;
  final DateTime date;
  final String motif;
  final StatutRendezVous statut;
  final String? observations;

  const RendezVous({
    this.id,
    required this.centreSanteId,
    required this.centreNom,
    required this.date,
    required this.motif,
    this.statut = StatutRendezVous.aVenir,
    this.observations,
  });

  bool get estPasse => date.isBefore(DateTime.now());

  RendezVous copyWith({
    int? id,
    int? centreSanteId,
    String? centreNom,
    DateTime? date,
    String? motif,
    StatutRendezVous? statut,
    String? observations,
  }) {
    return RendezVous(
      id: id ?? this.id,
      centreSanteId: centreSanteId ?? this.centreSanteId,
      centreNom: centreNom ?? this.centreNom,
      date: date ?? this.date,
      motif: motif ?? this.motif,
      statut: statut ?? this.statut,
      observations: observations ?? this.observations,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'centreSanteId': centreSanteId,
      'centreNom': centreNom,
      'date': date.toIso8601String(),
      'motif': motif,
      'statut': statut.name,
      'observations': observations,
    };
  }

  factory RendezVous.fromMap(Map<String, Object?> map) {
    return RendezVous(
      id: map['id'] as int?,
      centreSanteId: map['centreSanteId'] as int,
      centreNom: map['centreNom'] as String,
      date: DateTime.parse(map['date'] as String),
      motif: map['motif'] as String,
      statut: statutFromString(map['statut'] as String? ?? 'aVenir'),
      observations: map['observations'] as String?,
    );
  }
}
