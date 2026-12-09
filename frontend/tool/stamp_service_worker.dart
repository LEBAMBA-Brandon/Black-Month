// Après `flutter build web`, inscrit une version unique dans build/web/sw.js.
//
// Le navigateur ne cherche une mise à jour du service worker que si sw.js
// change d'un octet. Avec --web-content-hash, sw.js serait identique d'un
// déploiement à l'autre : on y injecte l'empreinte de precache_manifest.json.
//
// Usage : dart run tool/stamp_service_worker.dart [build/web]
import 'dart:io';

import 'package:crypto/crypto.dart';

void main(List<String> args) {
  final String buildDir = args.isEmpty ? 'build/web' : args.first;
  final File serviceWorker = File('$buildDir/sw.js');
  final File manifest = File('$buildDir/precache_manifest.json');

  if (!serviceWorker.existsSync()) {
    stderr.writeln(
      'Introuvable : ${serviceWorker.path}. Lancez d\'abord flutter build web.',
    );
    exitCode = 1;
    return;
  }
  if (!manifest.existsSync()) {
    stderr.writeln(
      'Introuvable : ${manifest.path}. Le build doit utiliser --web-content-hash.',
    );
    exitCode = 1;
    return;
  }

  final String version = sha256
      .convert(manifest.readAsBytesSync())
      .toString()
      .substring(0, 16);
  final String source = serviceWorker.readAsStringSync();
  if (!source.contains('__BUILD_VERSION__')) {
    stdout.writeln('sw.js déjà estampillé, rien à faire.');
    return;
  }
  serviceWorker.writeAsStringSync(
    source.replaceAll('__BUILD_VERSION__', version),
  );
  stdout.writeln('sw.js estampillé avec la version $version');
}
