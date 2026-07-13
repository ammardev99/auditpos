class VConfig {
  VConfig._();

  //==================================================
  // Application
  //==================================================

  static const String appName = "Audit POS";
  static const String packageName = "com.company.auditpos";

  //==================================================
  // Version
  //==================================================

  static const String version = "1.2.2";
  static const int build = 3;
  //==================================================
  // Compatibility
  //==================================================

  static const String billingVersion = "1.2.1";

  //==================================================
  // Build Date
  //==================================================

  static const String buildDate = "2026-07-13";

  //==================================================
  // Developer
  //==================================================

  static const String developer = "AmmarDev99";

  //==================================================
  // Display
  //==================================================

  static String get fullVersion => "v$version+$build";

  static String get about =>
      "$appName\n"
      "Version: $version+$build\n"
      "Billing Compatible: $billingVersion";
}
