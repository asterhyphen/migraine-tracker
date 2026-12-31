/// Utilities for formatting app version strings cleanly without raw `+build`
/// suffixes leaking into user-facing UI.
abstract final class VersionUtils {
  /// Returns a clean semantic version string prefixed with `v` (e.g. `v1.1.0`).
  ///
  /// Strips any embedded build metadata (`+1`, `+2`, etc.) or leading `v` so
  /// values like `"1.0.1+2"` or `"v1.0.0+1"` always render cleanly.
  static String formatDisplayVersion(String rawVersion) {
    final trimmed = rawVersion.trim();
    if (trimmed.isEmpty || trimmed == '-') return '-';
    final withoutBuild = trimmed.split('+').first.trim();
    final withoutPrefix = withoutBuild.replaceFirst(RegExp(r'^[vV]+'), '');
    if (withoutPrefix.isEmpty) return '-';
    return 'v$withoutPrefix';
  }

  /// Formats an optional build number (e.g. `"3"` -> `"Build 3"`).
  static String? formatBuildNumber(String? rawBuildNumber) {
    final trimmed = rawBuildNumber?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    return 'Build $trimmed';
  }
}
