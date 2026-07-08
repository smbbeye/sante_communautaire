import 'dart:math';

/// Classe métier représentant un centre ou poste de santé.
class CentreSante {
  final int? id;
  final String nom;
  final String adresse;
  final double latitude;
  final double longitude;
  final String typeStructure; // ex: "Centre de santé", "Poste de santé"
  final String horaires;
  final String telephone;

  const CentreSante({
    this.id,
    required this.nom,
    required this.adresse,
    required this.latitude,
    required this.longitude,
    required this.typeStructure,
    required this.horaires,
    required this.telephone,
  });

  /// Distance approximative en kilomètres par rapport à une position
  /// (formule de Haversine), utilisée pour trier les centres par proximité.
  double distanceKm(double lat, double lng) {
    const rTerre = 6371.0;
    final dLat = _radians(latitude - lat);
    final dLng = _radians(longitude - lng);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_radians(lat)) *
            cos(_radians(latitude)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return rTerre * c;
  }

  double _radians(double deg) => deg * pi / 180;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'nom': nom,
      'adresse': adresse,
      'latitude': latitude,
      'longitude': longitude,
      'typeStructure': typeStructure,
      'horaires': horaires,
      'telephone': telephone,
    };
  }

  factory CentreSante.fromMap(Map<String, Object?> map) {
    return CentreSante(
      id: map['id'] as int?,
      nom: map['nom'] as String,
      adresse: map['adresse'] as String,
      latitude: map['latitude'] as double,
      longitude: map['longitude'] as double,
      typeStructure: map['typeStructure'] as String,
      horaires: map['horaires'] as String,
      telephone: map['telephone'] as String,
    );
  }
}
