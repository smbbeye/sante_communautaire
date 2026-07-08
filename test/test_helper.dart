import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Configure sqflite pour fonctionner en pur Dart (sans plateforme mobile),
/// grâce à `sqflite_common_ffi`. À appeler une fois avant les tests qui
/// touchent à la base de données (services), dans un `setUpAll`.
void configurerBaseDeDonneesDeTest() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
}
