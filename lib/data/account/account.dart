import 'package:flutter/foundation.dart';
import 'package:pocketbase/pocketbase.dart';

/// Optional server-backed helpers are disabled in the standalone SynapseMax build.
const String accountServer = '';

class AccountUser {
  const AccountUser({
    required this.id,
    required this.email,
    required this.username,
    required this.name,
    required this.verified,
    this.bio = '',
    this.bannerUrl = '',
    this.private = false,
    this.dmsOff = false,
    this.hideActivity = false,
    this.onlineListHidden = false,
    this.statusMode = 'online',
    this.customStatus = '',
    this.termsAt,
    this.created,
    this.partyBanned = false,
  });
  final String id;
  final String email;
  final String username;
  final String name;
  final bool verified;

  // Party profile
  final String bio;
  final String bannerUrl;
  final bool private; // nobody else can add me; only friends see bio, banner, status line and activity
  final bool dmsOff; // nobody can message (otherwise friends can)
  final bool hideActivity; // don't show what I'm watching
  final bool onlineListHidden; // left out of Party's online list (private or not)
  final String statusMode; // online, idle, dnd, invisible
  final String customStatus;
  final DateTime? termsAt; // Party rules accepted
  final DateTime? created;
  final bool partyBanned; // removed from Party by an admin
}

/// Legacy model retained only so dormant Party source files still compile.
/// SynapseMax itself has no app-account, registration, login or cloud-sync system.
abstract final class Account {
  static final PocketBase pb = PocketBase('https://social-disabled.invalid');
  static final ValueNotifier<AccountUser?> user = ValueNotifier<AccountUser?>(null);

  static bool get signedIn => false;
  static Future<void> refresh() async {}
  static Future<void> reload() async {}
  static Future<void> updateProfile(Map<String, dynamic> body) async {}
  static String describe(Object error, {bool signingIn = false}) => 'This service is unavailable.';
}
