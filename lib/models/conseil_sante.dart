/// Classe métier représentant une fiche de conseil de santé.
class ConseilSante {
  final int? id;
  final String titre;
  final String theme; // ex: Hygiène, Nutrition, Vaccination, Grossesse
  final String contenu;
  final DateTime dateAjout;

  const ConseilSante({
    this.id,
    required this.titre,
    required this.theme,
    required this.contenu,
    required this.dateAjout,
  });

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'titre': titre,
      'theme': theme,
      'contenu': contenu,
      'dateAjout': dateAjout.toIso8601String(),
    };
  }

  factory ConseilSante.fromMap(Map<String, Object?> map) {
    return ConseilSante(
      id: map['id'] as int?,
      titre: map['titre'] as String,
      theme: map['theme'] as String,
      contenu: map['contenu'] as String,
      dateAjout: DateTime.parse(map['dateAjout'] as String),
    );
  }
}
