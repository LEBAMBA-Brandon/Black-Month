// Enregistrement du service worker et détection des nouvelles versions.
// Fichier séparé (et non script en ligne) pour respecter la CSP 'self'.
//
// Contrat avec Dart (lib/core/platform/browser_bridge_web.dart) :
//   window.bmUpdateReady   : true si une nouvelle version attend ;
//   événement 'bm-update-ready' sur window quand elle arrive ;
//   window.bmApplyUpdate() : active la nouvelle version puis recharge.
(function () {
  'use strict';

  window.bmUpdateReady = false;

  if (!('serviceWorker' in navigator)) return;

  // En développement (flutter run sur localhost), pas de cache : il
  // masquerait les modifications. Ajouter ?sw=1 à l'URL pour le tester.
  var isLocalDev = /^(localhost|127\.0\.0\.1|\[::1\])$/.test(location.hostname);
  if (isLocalDev && !/[?&]sw=1/.test(location.search)) return;

  var waitingWorker = null;

  function markUpdateReady(worker) {
    waitingWorker = worker;
    window.bmUpdateReady = true;
    window.dispatchEvent(new Event('bm-update-ready'));
  }

  window.bmApplyUpdate = function () {
    if (!waitingWorker) {
      location.reload();
      return;
    }
    navigator.serviceWorker.addEventListener(
      'controllerchange',
      function () { location.reload(); },
      { once: true }
    );
    waitingWorker.postMessage({ type: 'SKIP_WAITING' });
  };

  window.addEventListener('load', function () {
    navigator.serviceWorker
      .register('sw.js', { scope: './' })
      .then(function (registration) {
        // Une version attendait déjà (onglet resté ouvert pendant un déploiement).
        if (registration.waiting && navigator.serviceWorker.controller) {
          markUpdateReady(registration.waiting);
        }

        registration.addEventListener('updatefound', function () {
          var installing = registration.installing;
          if (!installing) return;
          installing.addEventListener('statechange', function () {
            // « installed » + un contrôleur existant = mise à jour, pas
            // première installation : on propose, on ne force pas (section 9.3).
            if (installing.state === 'installed' && navigator.serviceWorker.controller) {
              markUpdateReady(installing);
            }
          });
        });

        // Vérifie une nouvelle version à chaque retour sur l'appli, et
        // toutes les 30 minutes si elle reste ouverte.
        document.addEventListener('visibilitychange', function () {
          if (document.visibilityState === 'visible') registration.update();
        });
        setInterval(function () { registration.update(); }, 30 * 60 * 1000);
      })
      .catch(function (error) {
        console.warn('Service worker non enregistré :', error);
      });
  });
})();
