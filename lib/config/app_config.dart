/// Build-time configuration, injected from `.env.<flavor>` via
/// `--dart-define-from-file`. See docs/FLAVORS.md.
enum Flavor { dev, uat, prod }

class AppConfig {
  AppConfig._();

  static const String _flavor = String.fromEnvironment('FLAVOR', defaultValue: 'dev');
  static const String appName = String.fromEnvironment('APP_NAME', defaultValue: 'Jaykishan DEV');
  static const String androidApplicationId = String.fromEnvironment('ANDROID_APPLICATION_ID');
  static const String iosBundleId = String.fromEnvironment('IOS_BUNDLE_ID');
  static const String baseUrl = String.fromEnvironment('BASE_URL');
  static const bool enableLogging = bool.fromEnvironment('ENABLE_LOGGING');

  static Flavor get flavor => Flavor.values.firstWhere(
        (f) => f.name == _flavor,
        orElse: () => throw StateError(
          "Unknown FLAVOR '$_flavor'. Run with --dart-define-from-file=.env.<dev|uat|prod>",
        ),
      );

  static bool get isProd => flavor == Flavor.prod;
}
