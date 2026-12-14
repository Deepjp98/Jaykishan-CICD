import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../config/env_loader.dart';

/// Shows every value from `.env.dev`, `.env.uat` and `.env.prod`,
/// highlighting the flavor this build is running as.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: scheme.inversePrimary,
        title: Text('${AppConfig.appName} (${AppConfig.flavor.name})'),
      ),
      body: FutureBuilder<Map<Flavor, Map<String, String>>>(
        future: EnvLoader.loadAll(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Failed to load env files:\n${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final envs = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final flavor in Flavor.values)
                _EnvCard(
                  flavor: flavor,
                  values: envs[flavor]!,
                  isCurrent: flavor == AppConfig.flavor,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _EnvCard extends StatelessWidget {
  const _EnvCard({required this.flavor, required this.values, required this.isCurrent});

  final Flavor flavor;
  final Map<String, String> values;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isCurrent ? scheme.primary : scheme.outlineVariant,
          width: isCurrent ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(flavor.name.toUpperCase(), style: theme.textTheme.titleLarge),
                const SizedBox(width: 8),
                if (isCurrent)
                  Chip(
                    label: const Text('CURRENT'),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: scheme.primaryContainer,
                  ),
              ],
            ),
            const Divider(),
            for (final entry in values.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.key, style: theme.textTheme.labelMedium?.copyWith(color: scheme.outline)),
                    SelectableText(entry.value, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
