// Widget Cloudflare Turnstile (F-08). Implémentation navigateur dans
// turnstile_field_web.dart ; version neutre pour les tests sur la VM.
export 'turnstile_field_stub.dart'
    if (dart.library.js_interop) 'turnstile_field_web.dart';
