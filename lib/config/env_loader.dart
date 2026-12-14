import 'package:flutter/services.dart' show rootBundle;

import 'app_config.dart';

/// Reads the bundled `.env.<flavor>` files (declared as assets in pubspec.yaml)
/// into ordered key/value maps.
class EnvLoader {
  EnvLoader._();

  static Future<Map<Flavor, Map<String, String>>> loadAll() async {
    final result = <Flavor, Map<String, String>>{};
    for (final flavor in Flavor.values) {
      final raw = await rootBundle.loadString('.env.${flavor.name}');
      result[flavor] = parse(raw);
    }
    return result;
  }

  static Map<String, String> parse(String raw) {
    final map = <String, String>{};
    for (final line in raw.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
      final idx = trimmed.indexOf('=');
      if (idx <= 0) continue;
      map[trimmed.substring(0, idx).trim()] = trimmed.substring(idx + 1).trim();
    }
    return map;
  }
}
