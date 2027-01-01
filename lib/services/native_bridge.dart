import 'package:flutter/services.dart';

import '../models/app_config.dart';

class NativeBridge {
  static const _method = MethodChannel('com.gmtpc.volume_keys_changer/methods');
  static const _events = EventChannel('com.gmtpc.volume_keys_changer/events');

  Stream<Map<Object?, Object?>> get events => _events
      .receiveBroadcastStream()
      .where((e) => e is Map)
      .cast<Map<Object?, Object?>>();

  Future<AppConfig> getConfig() async {
    final map = await _method.invokeMapMethod<Object?, Object?>('getConfig');
    if (map == null) return const AppConfig();
    return AppConfig.fromMap(map);
  }

  Future<AppConfig> saveConfig(AppConfig config) async {
    final map = await _method.invokeMapMethod<Object?, Object?>(
      'saveConfig',
      config.toMap(),
    );
    if (map == null) return config;
    return AppConfig.fromMap(map);
  }

  Future<AppConfig> resetConfig() async {
    final map = await _method.invokeMapMethod<Object?, Object?>('resetConfig');
    if (map == null) return const AppConfig();
    return AppConfig.fromMap(map);
  }

  Future<PermissionStatus> getPermissions() async {
    final map =
        await _method.invokeMapMethod<Object?, Object?>('getPermissions');
    if (map == null) return const PermissionStatus();
    return PermissionStatus.fromMap(map);
  }

  Future<void> openPermission(String type) async {
    await _method.invokeMethod<void>('openPermission', {'type': type});
  }

  Future<void> testVibration(int intensity) async {
    await _method.invokeMethod<void>('testVibration', {'intensity': intensity});
  }

  Future<List<InstalledAppInfo>> getInstalledApps() async {
    final raw = await _method.invokeListMethod<Object?>('getInstalledApps');
    if (raw == null) return const [];
    return raw
        .whereType<Map<Object?, Object?>>()
        .map(InstalledAppInfo.fromMap)
        .where((app) => app.packageName.isNotEmpty)
        .toList(growable: false);
  }

  Future<ShortcutResult?> pickShortcut() async {
    final map = await _method.invokeMapMethod<Object?, Object?>('pickShortcut');
    if (map == null) return null;
    final uri = map['uri'] as String?;
    final label = (map['label'] as String?) ?? 'Shortcut';
    if (uri == null || uri.isEmpty) return null;
    return ShortcutResult(uri: uri, label: label);
  }

  Future<String?> getCacheDir() =>
      _method.invokeMethod<String>('getCacheDir');

  Future<String?> installApk(String path) =>
      _method.invokeMethod<String>('installApk', {'path': path});
}
