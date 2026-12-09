import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../platform/platform_providers.dart';
import '../sync/sync_controller.dart';
import '../theme/app_theme.dart';

/// Bandeaux globaux, en haut de chaque écran :
/// - hors ligne / actions en attente / tout est à jour (F-41) ;
/// - actions refusées par le serveur, avec leur message ;
/// - nouvelle version disponible (section 9.3).
class AppStatusBanners extends ConsumerWidget {
  const AppStatusBanners({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool online = ref.watch(networkStatusProvider);
    final SyncState sync = ref.watch(syncControllerProvider);
    final bool updateReady = ref.watch(appUpdateProvider);

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (updateReady) const _UpdateBanner(),
          if (!online || sync.pendingCount > 0)
            _SyncBanner(online: online, sync: sync),
          if (sync.rejectedMessages.isNotEmpty)
            _RejectedBanner(messages: sync.rejectedMessages),
        ],
      ),
    );
  }
}

class _SyncBanner extends ConsumerWidget {
  const _SyncBanner({required this.online, required this.sync});

  final bool online;
  final SyncState sync;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final StatusColors status = context.statusColors;
    final int n = sync.pendingCount;
    final String actions = n <= 1
        ? '$n action en attente'
        : '$n actions en attente';
    final String text = online
        ? (sync.isSyncing ? 'Synchronisation… $actions' : actions)
        : (n == 0 ? 'Hors ligne' : 'Hors ligne — $actions');

    return Material(
      color: online ? theme.colorScheme.secondaryContainer : status.warning,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: <Widget>[
              Icon(
                online ? Icons.sync_rounded : Icons.wifi_off_rounded,
                size: 18,
                color: online
                    ? theme.colorScheme.onSecondaryContainer
                    : status.onWarning,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  text,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: online
                        ? theme.colorScheme.onSecondaryContainer
                        : status.onWarning,
                  ),
                ),
              ),
              if (online && !sync.isSyncing && n > 0)
                TextButton(
                  onPressed: ref.read(syncControllerProvider.notifier).retryNow,
                  child: const Text('Réessayer'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RejectedBanner extends ConsumerWidget {
  const _RejectedBanner({required this.messages});

  final List<String> messages;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    return MaterialBanner(
      backgroundColor: theme.colorScheme.errorContainer,
      leading: Icon(
        Icons.info_outline_rounded,
        color: theme.colorScheme.onErrorContainer,
      ),
      content: Text(
        messages.join('\n'),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onErrorContainer,
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: ref.read(syncControllerProvider.notifier).dismissRejected,
          child: const Text('J\'ai compris'),
        ),
      ],
    );
  }
}

class _UpdateBanner extends ConsumerWidget {
  const _UpdateBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.tertiaryContainer,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.system_update_rounded,
                size: 18,
                color: theme.colorScheme.onTertiaryContainer,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Une nouvelle version est disponible.',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onTertiaryContainer,
                  ),
                ),
              ),
              TextButton(
                onPressed: ref.read(appUpdateProvider.notifier).apply,
                child: const Text('Mettre à jour'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
