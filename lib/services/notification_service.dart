import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Service dédié à la programmation des notifications locales (rappels de
/// médicaments et de rendez-vous). Isolé dans son propre service afin que
/// la logique métier (MedicamentService, RendezVousService) n'ait pas à
/// connaître le fonctionnement du plugin de notifications.
class NotificationService {
  NotificationService._interne();
  static final NotificationService instance = NotificationService._interne();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialise = false;

  Future<void> initialiser() async {
    if (_initialise) return;
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const settings =
        InitializationSettings(android: androidInit, iOS: iosInit);
    await _plugin.initialize(settings);
    _initialise = true;
  }

  Future<void> programmerRappelMedicament({
    required int id,
    required String nom,
    required String dosage,
    required String heure, // "HH:mm"
  }) async {
    await initialiser();
    // Programmation simplifiée : notification immédiate de confirmation.
    // Une programmation récurrente quotidienne à [heure] utiliserait
    // zonedSchedule avec matchDateTimeComponents: DateTimeComponents.time.
    await _plugin.show(
      id,
      'Rappel : $nom',
      'Prendre $dosage à $heure',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'rappels_medicaments',
          'Rappels de médicaments',
          channelDescription: 'Notifications de prise de médicaments',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> programmerRappelRendezVous({
    required int id,
    required String centreNom,
    required DateTime date,
  }) async {
    await initialiser();
    await _plugin.show(
      id,
      'Rendez-vous à venir',
      '$centreNom - ${date.day}/${date.month}/${date.year} à '
          '${date.hour.toString().padLeft(2, '0')}h${date.minute.toString().padLeft(2, '0')}',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'rappels_rdv',
          'Rappels de rendez-vous',
          channelDescription: 'Notifications de rendez-vous médicaux',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> annulerRappel(int id) async {
    await _plugin.cancel(id);
  }
}
