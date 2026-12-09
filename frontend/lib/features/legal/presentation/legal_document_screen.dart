import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/layout/breakpoints.dart';
import '../../../core/router/route_paths.dart';
import '../domain/legal_documents.dart';

/// Page juridique publique, lisible sans compte et hors ligne.
class LegalDocumentScreen extends StatelessWidget {
  const LegalDocumentScreen({super.key, required this.document});

  final LegalDocument document;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(document.title),
        leading: BackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(RoutePaths.home),
        ),
      ),
      body: ResponsiveCenter(
        maxWidth: 760,
        child: SelectionArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (LegalDocuments.isDraft) const _DraftNotice(),
              Text(
                'Version ${document.version}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              for (final (int index, LegalSection section)
                  in document.sections.indexed)
                _SectionView(number: index + 1, section: section),
            ],
          ),
        ),
      ),
    );
  }
}

class _DraftNotice extends StatelessWidget {
  const _DraftNotice();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        color: theme.colorScheme.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Document provisoire : il sera validé par l\'organisation avant '
            'l\'ouverture des inscriptions.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSecondaryContainer,
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionView extends StatelessWidget {
  const _SectionView({required this.number, required this.section});

  final int number;
  final LegalSection section;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '$number. ${section.heading}',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 6),
          for (final String paragraph in section.paragraphs)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(paragraph, style: theme.textTheme.bodyMedium),
            ),
        ],
      ),
    );
  }
}
