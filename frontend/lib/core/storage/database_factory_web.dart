import 'package:sembast_web/sembast_web.dart';

/// Navigateur : IndexedDB, qui survit à la fermeture de l'onglet (section 9.2).
DatabaseFactory get platformDatabaseFactory => databaseFactoryWeb;
