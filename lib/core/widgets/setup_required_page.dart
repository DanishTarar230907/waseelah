import 'package:flutter/material.dart';

/// Shown instead of crashing when the `.env` file still holds placeholders.
class SetupRequiredPage extends StatelessWidget {
  const SetupRequiredPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.settings_suggest_rounded, size: 64, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 16),
                Text('Setup needed', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 12),
                const Text(
                  'Add your Supabase project URL and anon key to the .env file (copy .env.example), then restart the app.\n\nSee README.md for the 5-minute backend setup.',
                  textAlign: TextAlign.center,
                ),
              ]),
            ),
          ),
        ),
      );
}
