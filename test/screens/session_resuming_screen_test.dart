import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moopro/crypto/local_unlock_store.dart';
import 'package:moopro/providers/auth_controller.dart';
import 'package:moopro/screens/session_resuming_screen.dart';
import 'package:moopro/vault/vault_registry.dart';

final _vault = VaultRegistryEntry(
  id: 'online-1',
  dbName: 'moopro_vault_online-1',
  kind: VaultKind.online,
  label: 'alice@example.com',
  email: 'alice@example.com',
  createdAt: DateTime(2026, 1, 1),
  lastOpenedAt: DateTime(2026, 1, 1),
);

class _RecordingAuthController extends AuthController {
  String? lastAction;

  _RecordingAuthController(super.ref)
    : super(knownVaultsOverride: () async => []);

  @override
  Future<void> cancelSessionResume() async {
    lastAction = 'cancelSessionResume';
  }

  @override
  Future<void> skipToOfflineCopy(VaultRegistryEntry vault) async {
    lastAction = 'skipToOfflineCopy';
  }
}

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  late _RecordingAuthController controller;

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith((ref) {
            controller = _RecordingAuthController(ref);
            return controller;
          }),
        ],
        child: MaterialApp(home: SessionResumingScreen(vault: _vault)),
      ),
    );
    await tester.pump();
  }

  testWidgets('shows only "Cancel" when this vault has no local-unlock cache', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Skip — use offline copy'), findsNothing);
  });

  testWidgets('tapping "Cancel" calls AuthController.cancelSessionResume', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.text('Cancel'));

    expect(controller.lastAction, 'cancelSessionResume');
  });

  testWidgets(
    'shows "Skip — use offline copy" once this vault\'s local-unlock cache '
    'is found, and tapping it calls skipToOfflineCopy',
    (tester) async {
      await LocalUnlockStore(vaultId: _vault.id)
          .enableAndStore(Uint8List.fromList(const [1, 2, 3]));
      await pump(tester);
      await tester.pump();

      expect(find.text('Skip — use offline copy'), findsOneWidget);

      await tester.tap(find.text('Skip — use offline copy'));

      expect(controller.lastAction, 'skipToOfflineCopy');
    },
  );

  testWidgets('system back triggers cancelSessionResume, not a real pop', (
    tester,
  ) async {
    await pump(tester);

    await tester.binding.handlePopRoute();
    await tester.pump();

    expect(controller.lastAction, 'cancelSessionResume');
  });
}
