import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../crypto/local_unlock_store.dart';
import '../providers/auth_controller.dart';
import '../vault/vault_registry.dart';
import '../widgets/app_startup_loading_screen.dart';

class SessionResumingScreen extends ConsumerStatefulWidget {
  const SessionResumingScreen({super.key, required this.vault});

  final VaultRegistryEntry vault;

  @override
  ConsumerState<SessionResumingScreen> createState() =>
      _SessionResumingScreenState();
}

class _SessionResumingScreenState extends ConsumerState<SessionResumingScreen> {
  bool? _hasOfflineCopy;

  @override
  void initState() {
    super.initState();
    LocalUnlockStore(vaultId: widget.vault.id).isOptedIn().then((value) {
      if (mounted) setState(() => _hasOfflineCopy = value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          ref.read(authControllerProvider.notifier).cancelSessionResume();
        }
      },
      child: Scaffold(
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Expanded(child: AppStartupLoadingIndicator()),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Signing in…',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: () => ref
                            .read(authControllerProvider.notifier)
                            .cancelSessionResume(),
                        child: const Text('Cancel'),
                      ),
                      if (_hasOfflineCopy == true)
                        OutlinedButton(
                          onPressed: () => ref
                              .read(authControllerProvider.notifier)
                              .skipToOfflineCopy(widget.vault),
                          child: const Text('Skip — use offline copy'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
