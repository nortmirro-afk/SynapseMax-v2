// Build-time configuration for SynapseMax's optional signed update feed.
//
// Copy this file to server_config.dart in this folder before a local build.
// The GitHub Actions APK workflow does this automatically.
//
// SynapseMax has no app-account server, login, registration or cloud-profile service.
// Leave the list empty to disable update checks until you publish a signed latest.json.

/// Update-feed addresses, checked in order. See scripts/make_update.py.
const updateListAddresses = <String>[];
