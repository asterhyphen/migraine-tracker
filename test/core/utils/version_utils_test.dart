import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_tracker/core/utils/version_utils.dart';

void main() {
  test('formatDisplayVersion strips +build suffix and normalizes v prefix', () {
    expect(VersionUtils.formatDisplayVersion('1.0.1+2'), 'v1.0.1');
    expect(VersionUtils.formatDisplayVersion('1.0.0+1'), 'v1.0.0');
    expect(VersionUtils.formatDisplayVersion('v1.2.3+10'), 'v1.2.3');
    expect(VersionUtils.formatDisplayVersion('2.0.0'), 'v2.0.0');
    expect(VersionUtils.formatDisplayVersion('  '), '-');
    expect(VersionUtils.formatDisplayVersion('-'), '-');
  });

  test('formatBuildNumber formats non-empty build numbers cleanly', () {
    expect(VersionUtils.formatBuildNumber('3'), 'Build 3');
    expect(VersionUtils.formatBuildNumber(''), isNull);
    expect(VersionUtils.formatBuildNumber(null), isNull);
  });
}
