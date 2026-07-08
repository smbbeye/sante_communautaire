import 'package:flutter_test/flutter_test.dart';
import 'package:sante_communautaire/models/centre_sante.dart';
import 'package:sante_communautaire/models/rendez_vous.dart';

void main() {
  group('CentreSante - calcul de distance', () {
    test('distanceKm retourne 0 pour un point identique', () {
      const centre = CentreSante(
        nom: 'Centre test',
        adresse: 'Adresse test',
        latitude: 14.6928,
        longitude: -17.4467,
        typeStructure: 'Centre de santé',
        horaires: '24h/24',
        telephone: '00000000',
      );

      expect(centre.distanceKm(14.6928, -17.4467), closeTo(0, 0.001));
    });

    test('distanceKm augmente avec l\'éloignement géographique', () {
      const centre = CentreSante(
        nom: 'Centre test',
        adresse: 'Adresse test',
        latitude: 14.75,
        longitude: -17.47,
        typeStructure: 'Centre de santé',
        horaires: '24h/24',
        telephone: '00000000',
      );

      final distanceProche = centre.distanceKm(14.75, -17.47);
      final distanceLointaine = centre.distanceKm(16.0, -16.0);

      expect(distanceLointaine, greaterThan(distanceProche));
    });
  });

  group('RendezVous - statut', () {
    test('estPasse est vrai pour une date antérieure à maintenant', () {
      final rdv = RendezVous(
        centreSanteId: 1,
        centreNom: 'Centre test',
        date: DateTime.now().subtract(const Duration(days: 1)),
        motif: 'Consultation',
      );

      expect(rdv.estPasse, isTrue);
    });

    test('estPasse est faux pour une date future', () {
      final rdv = RendezVous(
        centreSanteId: 1,
        centreNom: 'Centre test',
        date: DateTime.now().add(const Duration(days: 1)),
        motif: 'Consultation',
      );

      expect(rdv.estPasse, isFalse);
    });

    test('libelle du statut correspond au statut', () {
      expect(StatutRendezVous.aVenir.libelle, 'À venir');
      expect(StatutRendezVous.termine.libelle, 'Terminé');
      expect(StatutRendezVous.annule.libelle, 'Annulé');
    });
  });
}
