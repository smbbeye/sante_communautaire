import '../models/centre_sante.dart';
import '../models/conseil_sante.dart';
import 'centre_service.dart';
import 'conseil_service.dart';
import 'database_service.dart';

/// Insère un jeu de données minimal au tout premier lancement, afin que
/// l'application ne soit pas vide (conseils de santé et centres de santé).
/// Les rendez-vous et rappels, eux, sont créés par l'utilisateur.
class DonneesDemoService {
  static Future<void> initialiserSiNecessaire() async {
    final db = await DatabaseService.instance.database;
    final count = await db.rawQuery('SELECT COUNT(*) as n FROM conseils_sante');
    final dejaInitialise = (count.first['n'] as int) > 0;
    if (dejaInitialise) return;

    final conseilService = ConseilService();
    final centreService = CentreService();

    final maintenant = DateTime.now();
    await conseilService.ajouter(ConseilSante(
      titre: 'Hygiène et eau potable',
      theme: 'Hygiène',
      contenu:
          'Faites bouillir ou traitez l\'eau de boisson. Lavez-vous les mains '
          'au savon avant les repas et après le passage aux toilettes.',
      dateAjout: maintenant,
    ));
    await conseilService.ajouter(ConseilSante(
      titre: 'Vaccination des enfants',
      theme: 'Vaccination',
      contenu:
          'Respectez le calendrier vaccinal de votre enfant. Les vaccins '
          'protègent contre des maladies graves et évitables.',
      dateAjout: maintenant,
    ));
    await conseilService.ajouter(ConseilSante(
      titre: 'Alimentation de la mère allaitante',
      theme: 'Grossesse',
      contenu:
          'Variez l\'alimentation, buvez suffisamment d\'eau et poursuivez '
          'les consultations postnatales recommandées.',
      dateAjout: maintenant,
    ));

    await centreService.ajouter(const CentreSante(
      nom: 'Centre de santé Yoff',
      adresse: 'Yoff, Dakar',
      latitude: 14.7500,
      longitude: -17.4700,
      typeStructure: 'Centre de santé',
      horaires: 'Ouvert 24h/24',
      telephone: '33 000 00 00',
    ));
    await centreService.ajouter(const CentreSante(
      nom: 'Poste de santé Ouakam',
      adresse: 'Ouakam, Dakar',
      latitude: 14.7167,
      longitude: -17.4833,
      typeStructure: 'Poste de santé',
      horaires: 'Ouvert jusqu\'à 18h',
      telephone: '33 000 00 01',
    ));
    await centreService.ajouter(const CentreSante(
      nom: 'Poste de santé Ngor',
      adresse: 'Ngor, Dakar',
      latitude: 14.7460,
      longitude: -17.5170,
      typeStructure: 'Poste de santé',
      horaires: 'Ouvert jusqu\'à 17h',
      telephone: '33 000 00 02',
    ));
  }
}
