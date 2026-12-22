import 'dart:async';

import 'package:echoes_of_india_client/echoes_of_india_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

/// Brings the Flutter auth session-manager extension (`client.auth`, with its
/// `authInfoListenable`) into every screen that imports this file.
export 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart'
    show FlutterAuthSessionManagerExtension;

/// Base URL of the Serverpod API.
///
/// When the app is built for the web and served by the Serverpod web server,
/// `assets/config.json` is generated from the configured API address. For a
/// physical phone, pass `--dart-define=SERVER_URL=http://<your-lan-ip>:8085`.
final serverUrl = getServerUrl();

/// The single generated client used by the whole app. It is created once in
/// `main.dart` and exposed to Riverpod through `clientProvider`.
late final Client client;

Future<void> initializeClient() async {
  client =
      Client(
          await serverUrl,
          connectionTimeout: const Duration(seconds: 15),
        )
        ..connectivityMonitor = FlutterConnectivityMonitor()
        ..authSessionManager = FlutterAuthSessionManager();
  unawaited(client.auth.initialize());
}
