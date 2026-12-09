import 'package:material_ui/material_ui.dart';

/// Hors navigateur (tests VM) : pas de Turnstile, un jeton factice est fourni.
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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => widget.onTokenChanged('vm-test-token'),
    );
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
