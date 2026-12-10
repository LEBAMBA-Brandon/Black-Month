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
(function () {
  'use strict';

  // Au-delà, on prévient l'utilisateur (réseau 3G lent, fichier bloqué...).
  var SLOW_LOADING_MS = 20000;
  var started = false;

  // Langue choisie dans l'appli (anglais par défaut), recopiée par Flutter
  // dans localStorage pour que cet écran parle la même langue.
  var FR = false;
  try { FR = localStorage.getItem('bm_lang') === 'fr'; } catch (e) { FR = false; }
  function tr(en, fr) { return FR ? fr : en; }
  if (FR) {
    document.documentElement.lang = 'fr';
    var loadingText = document.querySelector('#bm-splash p');
    if (loadingText) loadingText.textContent = 'Chargement de Black Month Science…';
  }

  function splash() {
    return document.getElementById('bm-splash');
  }

  // Remplace le spinner par un message clair et un bouton « Recharger » :
  // l'écran de chargement ne doit jamais rester figé sans explication.
  function showLoadingProblem(message, isError) {
    var el = splash();
    if (!el) return;
    el.classList.add(isError ? 'bm-error' : 'bm-slow');
    var text = el.querySelector('p');
    if (text) text.textContent = message;
    if (!el.querySelector('button')) {
      var button = document.createElement('button');
      button.type = 'button';
      button.textContent = tr('Reload', 'Recharger');
      button.addEventListener('click', function () { location.reload(); });
      el.appendChild(button);
    }
  }

  var slowTimer = setTimeout(function () {
    if (!started) {
      showLoadingProblem(
        tr('Loading is taking longer than expected. Check your connection, or reload the page.',
          'Le chargement prend plus de temps que prévu. Vérifiez votre connexion, ou rechargez la page.'),
        false
      );
    }
  }, SLOW_LOADING_MS);

  function fail(error) {
    clearTimeout(slowTimer);
    console.error('Échec du démarrage de Black Month Science :', error);
    showLoadingProblem(
      tr("The app could not start. Reload the page; if the problem persists, try another browser.",
        "L'application n'a pas pu démarrer. Rechargez la page ; si le problème continue, essayez un autre navigateur."),
      true
    );
  }

  try {
    _flutter.loader
      .load({
        config: {
          wasmAllowList: {
            blink: true,
            webkit: true,
            gecko: true,
          },
        },
        onEntrypointLoaded: async function (engineInitializer) {
          try {
            var appRunner = await engineInitializer.initializeEngine();
            started = true;
            clearTimeout(slowTimer);
            var el = splash();
            if (el) {
              el.classList.add('bm-hidden');
              setTimeout(function () { el.remove(); }, 250);
            }
            await appRunner.runApp();
          } catch (error) {
            fail(error);
          }
        },
      })
      .catch(fail);
  } catch (error) {
    fail(error);
  }
})();
