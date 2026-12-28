/// When false (production / MySQL), empty catalog lists return [] instead of in-memory demo data.
abstract final class CatalogDemoFallback {
  static bool enabled = false;
}
