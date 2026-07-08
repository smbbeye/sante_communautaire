import 'package:flutter_test/flutter_test.dart';
import 'package:sante_communautaire/models/medicament.dart';

void main() {
  group('Medicament - logique métier', () {
    test('traitementEnCours est vrai pendant la période du traitement', () {
      final medicament = Medicament(
        nom: 'Amoxicilline',
        dosage: '500mg',
        heure: '08:00',
        dateDebut: DateTime.now().subtract(const Duration(days: 1)),
        dureeJours: 5,
      );

      expect(medicament.traitementEnCours, isTrue);
    });

    test('traitementEnCours est faux après la fin du traitement', () {
      final medicament = Medicament(
        nom: 'Amoxicilline',
        dosage: '500mg',
        heure: '08:00',
        dateDebut: DateTime.now().subtract(const Duration(days: 10)),
        dureeJours: 5,
      );

      expect(medicament.traitementEnCours, isFalse);
    });

    test('dateFin est calculée à partir de dateDebut + dureeJours', () {
      final debut = DateTime(2026, 1, 1);
      final medicament = Medicament(
        nom: 'Fer',
        dosage: '1 comprimé',
        heure: '13:00',
        dateDebut: debut,
        dureeJours: 10,
      );

      expect(medicament.dateFin, DateTime(2026, 1, 11));
    });

    test('toMap/fromMap conservent les données', () {
      final original = Medicament(
        id: 1,
        nom: 'Paracétamol',
        dosage: '500mg',
        heure: '20:00',
        dateDebut: DateTime(2026, 6, 1),
        dureeJours: 3,
        prisAujourdHui: true,
      );

      final reconstruit = Medicament.fromMap(original.toMap());

      expect(reconstruit.nom, original.nom);
      expect(reconstruit.dosage, original.dosage);
      expect(reconstruit.heure, original.heure);
      expect(reconstruit.dureeJours, original.dureeJours);
      expect(reconstruit.prisAujourdHui, isTrue);
    });
  });
}
