import 'package:material_ui/material_ui.dart';

/// Classes de largeur Material 3 : téléphone, tablette, desktop.
enum WindowSize {
  compact,
  medium,
  expanded;

  static WindowSize of(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    if (width < 600) return WindowSize.compact;
    if (width < 1024) return WindowSize.medium;
    return WindowSize.expanded;
  }

  /// Marge horizontale conseillée pour cette classe de largeur.
  double get horizontalPadding => switch (this) {
    WindowSize.compact => 16,
    WindowSize.medium => 32,
    WindowSize.expanded => 48,
  };
}

/// Centre son contenu et limite sa largeur, pour que les formulaires et les
/// écrans de lecture restent confortables sur tablette et desktop.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({
    super.key,
    required this.child,
    this.maxWidth = 560,
    this.scrollable = true,
  });

  final Widget child;
  final double maxWidth;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final WindowSize size = WindowSize.of(context);
    final Widget content = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: size.horizontalPadding,
        vertical: 24,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
    return SafeArea(
      child: Center(
        child: scrollable ? SingleChildScrollView(child: content) : content,
      ),
    );
  }
}
