import 'package:flutter/material.dart';

/// The former social/Party area is intentionally unavailable in standalone SynapseMax.
/// Keeping this route as an empty compatibility page avoids exposing account or sign-in UI.
class PartyPage extends StatelessWidget {
  const PartyPage({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
