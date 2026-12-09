{{flutter_js}}
{{flutter_build_config}}

// Chargement de Flutter : WebAssembly (skwasm) là où le navigateur le permet,
// JavaScript (canvaskit) sinon. Section 6.1 du cahier des charges.
//
// Par défaut, Flutter n'active Wasm que sur Blink (Chrome, Edge, Samsung
// Internet). Safari 26.2+ (webkit) et Firefox 147+ (gecko) le supportent mais
// doivent être autorisés explicitement. Clés vérifiées dans le SDK 3.50 :
// flutter_js/src/browser_environment.js -> { blink, gecko, webkit, unknown }.
// Si un problème apparaît sur un moteur, passer sa valeur à false : ce
// navigateur recevra le build JavaScript (plan B), sans changer le code Dart.
_flutter.loader.load({
  config: {
    wasmAllowList: {
      blink: true,
      webkit: true,
      gecko: true,
    },
  },
  onEntrypointLoaded: async function (engineInitializer) {
    const appRunner = await engineInitializer.initializeEngine();
    const splash = document.getElementById('bm-splash');
    if (splash) {
      splash.classList.add('bm-hidden');
      setTimeout(function () { splash.remove(); }, 250);
    }
    await appRunner.runApp();
  },
});
