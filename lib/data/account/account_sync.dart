import 'package:flutter/foundation.dart';

/// Local-only compatibility descriptor. Cloud account syncing is disabled in SynapseMax.
class SyncSource {
  const SyncSource({
    required this.kind,
    required this.snapshot,
    required this.apply,
    required this.changes,
    required this.timeOf,
  });

  final String kind;
  final Future<Map<String, Map<String, dynamic>>> Function() snapshot;
  final Future<void> Function(String key, Map<String, dynamic>? data) apply;
  final Listenable changes;
  final int? Function(Map<String, dynamic> data) timeOf;
}

/// Kept as a no-op for legacy callers; no data is uploaded or synchronized.
abstract final class AccountSync {
  static Future<void> initialize([List<SyncSource> sources = const []]) async {}
  static void pause() {}
  static void resume() {}
}
