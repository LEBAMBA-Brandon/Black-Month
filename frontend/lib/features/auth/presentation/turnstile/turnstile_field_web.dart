import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

import '../../../../core/config/app_config.dart';

// Interop avec l'API JavaScript de Turnstile, uniquement via
// `dart:js_interop` et `package:web` (compatibles WebAssembly).
// https://developers.cloudflare.com/turnstile/get-started/client-side-rendering/

@JS('turnstile')
external _TurnstileApi? get _turnstileApi;

extension type _TurnstileApi._(JSObject _) implements JSObject {
  external JSString? render(web.HTMLElement container, JSObject options);
  external void reset(JSString widgetId);
  external void remove(JSString widgetId);
}

const String _scriptUrl =
    'https://challenges.cloudflare.com/turnstile/v0/api.js?render=explicit';

Completer<void>? _scriptLoading;

/// Charge le script Turnstile une seule fois pour toute l'appli.
Future<void> _loadScript() {
  final Completer<void>? existing = _scriptLoading;
  if (existing != null) return existing.future;

  final Completer<void> completer = Completer<void>();
  _scriptLoading = completer;
  if (_turnstileApi != null) {
    completer.complete();
    return completer.future;
  }
  final web.HTMLScriptElement script = web.HTMLScriptElement()
    ..src = _scriptUrl
    ..async = true;
  script.onload = ((web.Event _) {
    if (!completer.isCompleted) completer.complete();
  }).toJS;
  script.onerror = ((web.Event _) {
    _scriptLoading = null; // un nouvel essai rechargera le script
    if (!completer.isCompleted) {
      completer.completeError(StateError('Script Turnstile non chargé'));
    }
  }).toJS;
  web.document.head?.appendChild(script);
  return completer.future;
}

enum _TurnstileStatus { loading, ready, error }

/// Défi anti-robot affiché dans le formulaire d'inscription.
///
/// [onTokenChanged] reçoit le jeton quand le défi est réussi, puis `null`
/// quand il expire ou échoue. Incrémenter [resetCount] demande un nouveau
/// défi (un jeton n'est valable qu'une fois).
class TurnstileField extends StatefulWidget {
  const TurnstileField({
    super.key,
    required this.onTokenChanged,
    this.resetCount = 0,
  });

  final ValueChanged<String?> onTokenChanged;
  final int resetCount;

  @override
  State<TurnstileField> createState() => _TurnstileFieldState();
}

class _TurnstileFieldState extends State<TurnstileField> {
  _TurnstileStatus _status = _TurnstileStatus.loading;
  web.HTMLElement? _container;
  String? _widgetId;

  @override
  void didUpdateWidget(TurnstileField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetCount != widget.resetCount) _reset();
  }

  @override
  void dispose() {
    final String? id = _widgetId;
    if (id != null) {
      try {
        _turnstileApi?.remove(id.toJS);
      } on Object {
        // Le widget a déjà disparu du DOM : rien à faire.
      }
    }
    super.dispose();
  }

  void _onElementCreated(Object element) {
    _container = element as web.HTMLElement;
    // L'élément n'est attaché au DOM qu'après la frame en cours.
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_render()));
  }

  Future<void> _render() async {
    final web.HTMLElement? container = _container;
    if (container == null || !mounted) return;
    setState(() => _status = _TurnstileStatus.loading);
    try {
      await _loadScript();
      final _TurnstileApi? api = _turnstileApi;
      if (api == null || !mounted) throw StateError('API Turnstile absente');

      final JSObject options = JSObject()
        ..setProperty('sitekey'.toJS, AppConfig.turnstileSiteKey.toJS)
        ..setProperty('language'.toJS, 'fr'.toJS)
        ..setProperty('theme'.toJS, 'auto'.toJS)
        ..setProperty('size'.toJS, 'flexible'.toJS)
        ..setProperty('callback'.toJS, _onSuccess.toJS)
        ..setProperty('expired-callback'.toJS, _onExpired.toJS)
        ..setProperty('error-callback'.toJS, _onError.toJS);
      _widgetId = api.render(container, options)?.toDart;
      if (mounted) setState(() => _status = _TurnstileStatus.ready);
    } on Object {
      if (mounted) setState(() => _status = _TurnstileStatus.error);
      widget.onTokenChanged(null);
    }
  }

  void _onSuccess(JSString token) {
    if (!mounted) return;
    setState(() => _status = _TurnstileStatus.ready);
    widget.onTokenChanged(token.toDart);
  }

  void _onExpired() {
    if (mounted) widget.onTokenChanged(null);
  }

  void _onError(JSAny? code) {
    if (!mounted) return;
    setState(() => _status = _TurnstileStatus.error);
    widget.onTokenChanged(null);
  }

  void _reset() {
    widget.onTokenChanged(null);
    final String? id = _widgetId;
    final _TurnstileApi? api = _turnstileApi;
    if (id == null || api == null) {
      unawaited(_render());
      return;
    }
    try {
      api.reset(id.toJS);
      setState(() => _status = _TurnstileStatus.ready);
    } on Object {
      unawaited(_render());
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Hauteur officielle du widget Turnstile : 65 px.
        SizedBox(
          height: _status == _TurnstileStatus.error ? 0 : 68,
          child: HtmlElementView.fromTagName(
            tagName: 'div',
            onElementCreated: _onElementCreated,
          ),
        ),
        if (_status == _TurnstileStatus.loading)
          Text(
            'Chargement de la vérification anti-robot…',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        if (_status == _TurnstileStatus.error)
          Row(
            children: <Widget>[
              Icon(Icons.shield_outlined, color: theme.colorScheme.error),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'La vérification anti-robot n\'a pas pu se charger. '
                  'Vérifiez votre connexion puis réessayez.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
              TextButton(onPressed: _render, child: const Text('Réessayer')),
            ],
          ),
      ],
    );
  }
}
