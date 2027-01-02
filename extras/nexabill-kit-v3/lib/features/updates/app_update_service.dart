import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

class UpdateManifest {
  final int latestBuildNumber;
  final String latestVersionName;
  final int minSupportedBuildNumber;
  final String apkUrl;
  final bool forceUpdate;
  final String changelog;

  const UpdateManifest({
    required this.latestBuildNumber,
    required this.latestVersionName,
    required this.minSupportedBuildNumber,
    required this.apkUrl,
    required this.forceUpdate,
    required this.changelog,
  });

  factory UpdateManifest.fromJson(Map<String, dynamic> json) => UpdateManifest(
        latestBuildNumber: json['latest_build_number'] as int,
        latestVersionName: json['latest_version_name'] as String,
        minSupportedBuildNumber: json['min_supported_build_number'] as int? ?? 1,
        apkUrl: json['apk_url'] as String,
        forceUpdate: json['force_update'] as bool? ?? false,
        changelog: json['changelog'] as String? ?? '',
      );
}

class AppUpdateService {
  final Uri manifestUrl;
  const AppUpdateService(this.manifestUrl);

  Future<({bool hasUpdate, bool isForced, UpdateManifest manifest})> checkForUpdate() async {
    final res = await http.get(manifestUrl);
    if (res.statusCode != 200) {
      throw StateError('Failed to fetch update manifest: HTTP ${res.statusCode}');
    }
    final manifest = UpdateManifest.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    final pkg = await PackageInfo.fromPlatform();
    final currentBuild = int.tryParse(pkg.buildNumber) ?? 0;
    return (
      hasUpdate: manifest.latestBuildNumber > currentBuild,
      isForced: manifest.forceUpdate || currentBuild < manifest.minSupportedBuildNumber,
      manifest: manifest,
    );
  }
}
