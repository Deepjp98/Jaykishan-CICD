import 'package:flutter/material.dart';

import '../config/app_config.dart';

/// Shows the configuration of the environment this build was compiled for
/// (values come from `--dart-define-from-file=.env.<flavor>`).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final values = <String, String>{
      'FLAVOR': AppConfig.flavor.name,
      'APP_NAME': AppConfig.appName,
      'ANDROID_APPLICATION_ID': AppConfig.androidApplicationId,
      'IOS_BUNDLE_ID': AppConfig.iosBundleId,
      'BASE_URL': AppConfig.baseUrl,
      'ENABLE_LOGGING': AppConfig.enableLogging.toString(),
    };
    return Scaffold(
      appBar: AppBar(
        backgroundColor: scheme.inversePrimary,
        title: Text('${AppConfig.appName} (${AppConfig.flavor.name})'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: scheme.primary, width: 2),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppConfig.flavor.name.toUpperCase(), style: theme.textTheme.titleLarge),
                  const Divider(),
                  for (final entry in values.entries)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(entry.key,
                              style: theme.textTheme.labelMedium?.copyWith(color: scheme.outline)),
                          SelectableText(entry.value.isEmpty ? '—' : entry.value),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
