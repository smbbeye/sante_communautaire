import 'package:flutter_test/flutter_test.dart';
import 'package:sante_communautaire/models/rendez_vous.dart';
import 'package:sante_communautaire/services/rendez_vous_service.dart';

import '../test_helper.dart';

void main() {
  setUpAll(() {
    configurerBaseDeDonneesDeTest();
  });

  group('RendezVousService', () {
    late RendezVousService service;

    setUp(() {
      service = RendezVousService();
    });

    test('creer() puis obtenirAVenir() retrouve le rendez-vous créé', () async {
      final id = await service.creer(RendezVous(
        centreSanteId: 1,
        centreNom: 'Centre de santé Yoff',
        date: DateTime.now().add(const Duration(days: 2)),
        motif: 'Consultation prénatale',
      ));

      final aVenir = await service.obtenirAVenir();

      expect(id, isPositive);
      expect(aVenir.any((r) => r.motif == 'Consultation prénatale'), isTrue);
    });

    test('annuler() change le statut du rendez-vous', () async {
      final id = await service.creer(RendezVous(
        centreSanteId: 1,
        centreNom: 'Poste de santé Ouakam',
        date: DateTime.now().add(const Duration(days: 3)),
        motif: 'Vaccination',
      ));

      await service.annuler(id);
      final tous = await service.obtenirTous();
      final rdv = tous.firstWhere((r) => r.id == id);

      expect(rdv.statut, StatutRendezVous.annule);
    });

    test('terminerAvecObservations() déplace le rendez-vous vers l\'historique', () async {
      final id = await service.creer(RendezVous(
        centreSanteId: 2,
        centreNom: 'Poste de santé Ngor',
        date: DateTime.now().add(const Duration(days: 1)),
        motif: 'Consultation générale',
      ));

      await service.terminerAvecObservations(id, 'RAS, prochain contrôle dans 1 mois.');
      final historique = await service.obtenirHistorique();

      expect(historique.any((r) => r.id == id && r.observations != null), isTrue);
    });
  });
}
