import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../l10n/app_strings.dart';
import '../models/app_config.dart';
import '../services/beta_updater.dart';
import '../services/native_bridge.dart';

class AppController extends ChangeNotifier {
  AppController({NativeBridge? bridge}) : _bridge = bridge ?? NativeBridge();

  final NativeBridge _bridge;
  StreamSubscription<Map<Object?, Object?>>? _eventSub;

  AppConfig _config = const AppConfig();
  PermissionStatus _permissions = const PermissionStatus();
  bool _isLoading = true;
  String? _loadError;
  int _pausedRemainingSec = 0;
  bool _isUpdatingBeta = false;
  double _updateProgress = 0.0;
  String? _updateDetail;

  final StreamController<String> _messages =
      StreamController<String>.broadcast();

  AppConfig get config => _config;
  PermissionStatus get permissions => _permissions;
  bool get isLoading => _isLoading;
  String? get loadError => _loadError;
  int get pausedRemainingSec => _pausedRemainingSec;
  bool get isUpdatingBeta => _isUpdatingBeta;
  double get updateProgress => _updateProgress;
  String? get updateDetail => _updateDetail;
  AppStrings get strings => AppStrings(_config.locale);
  Stream<String> get messages => _messages.stream;

  bool get isEffectivelyActive =>
      _config.serviceEnabled && _permissions.accessibility;

  Future<void> init() async {
    _isLoading = true;
    _loadError = null;
    notifyListeners();
    try {
      _config = await _bridge.getConfig();
      _permissions = await _bridge.getPermissions();
      _eventSub?.cancel();
      _eventSub = _bridge.events.listen(_handleEvent);
    } on MissingPluginException {
      // Allow widget tests and preview mode without native Android channel.
      _config = const AppConfig();
      _permissions = const PermissionStatus();
    } catch (e) {
      _loadError = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshPermissions() async {
    try {
      _permissions = await _bridge.getPermissions();
      notifyListeners();
    } on MissingPluginException {
      // Ignore in test environments.
    }
  }

  void _handleEvent(Map<Object?, Object?> event) {
    final type = event['type'];
    if (type == 'accessibility') {
      final connected = (event['connected'] as bool?) ?? false;
      _permissions = PermissionStatus(
        accessibility: connected || _permissions.accessibility,
        accessibilityConnected: connected,
        writeSettings: _permissions.writeSettings,
        dnd: _permissions.dnd,
        battery: _permissions.battery,
        notifications: _permissions.notifications,
      );
      refreshPermissions();
    } else if (type == 'paused') {
      _pausedRemainingSec = (event['remainingSeconds'] as num?)?.toInt() ?? 0;
      notifyListeners();
    } else if (type == 'info') {
      final msg = event['message'] as String?;
      if (msg != null && msg.isNotEmpty) {
        _messages.add(msg);
      }
    }
  }

  Future<void> _updateConfig(AppConfig next) async {
    final previous = _config;
    _config = next;
    notifyListeners();
    try {
      _config = await _bridge.saveConfig(next);
      notifyListeners();
    } on MissingPluginException {
      // Keep local state in test/preview mode.
    } catch (_) {
      _config = previous;
      notifyListeners();
    }
  }

  Future<void> setServiceEnabled(bool value) async {
    if (value && !_permissions.accessibility) {
      await openPermission('accessibility');
    }
    await _updateConfig(_config.copyWith(serviceEnabled: value));
  }

  Future<void> setBypassVolumeDialog(bool value) =>
      _updateConfig(_config.copyWith(bypassVolumeDialog: value));

  Future<void> setScreenOffFallback(bool value) async {
    if (value && !_permissions.notifications) {
      await openPermission('notifications');
    }
    await _updateConfig(_config.copyWith(screenOffFallbackEnabled: value));
  }

  Future<void> setLocale(AppLocale locale) =>
      _updateConfig(_config.copyWith(locale: locale));

  Future<void> setDoubleEnabled({required bool isUp, required bool value}) {
    final next = isUp
        ? _config.copyWith(upDoubleEnabled: value)
        : _config.copyWith(downDoubleEnabled: value);
    return _updateConfig(next);
  }

  Future<void> setVibrateOnPress(bool value) =>
      _updateConfig(_config.copyWith(vibrateOnPress: value));

  Future<void> setVibrationIntensity(int value, {bool test = false}) async {
    final clamped = value.clamp(0, 100);
    await _updateConfig(_config.copyWith(vibrationIntensity: clamped));
    if (test && _config.vibrateOnPress) {
      try {
        await _bridge.testVibration(clamped);
      } on MissingPluginException {
        // Ignore in test environments.
      }
    }
  }

  Future<void> setSlotAction(
    String slotKey,
    String actionId, {
    String? extra,
    String? extraLabel,
  }) {
    return _updateConfig(
      _config.withSlotAction(
        slotKey,
        actionId,
        extra: extra,
        extraLabel: extraLabel,
      ),
    );
  }

  Future<void> resetToDefault() async {
    try {
      _config = await _bridge.resetConfig();
    } on MissingPluginException {
      _config = AppConfig(
        locale: _config.locale,
        serviceEnabled: _config.serviceEnabled,
      );
    }
    notifyListeners();
    _messages.add(strings.resetDone);
  }

  Future<void> openPermission(String type) async {
    try {
      await _bridge.openPermission(type);
    } on MissingPluginException {
      // Ignore in test environments.
    }
  }

  Future<List<InstalledAppInfo>> loadInstalledApps() =>
      _bridge.getInstalledApps();

  Future<ShortcutResult?> pickShortcut() async {
    try {
      return await _bridge.pickShortcut();
    } on MissingPluginException {
      return null;
    }
  }

  Future<void> startBetaUpdate() async {
    if (_isUpdatingBeta) return;
    _isUpdatingBeta = true;
    _updateProgress = 0.05;
    _updateDetail = strings.isVi ? 'Đang kiểm tra...' : 'Checking...';
    notifyListeners();

    final err = await BetaUpdater.downloadAndInstallUpdate(
      bridge: _bridge,
      isVi: strings.isVi,
      onProgress: (progress, detail) {
        _updateProgress = progress;
        _updateDetail = detail;
        notifyListeners();
      },
    );

    _isUpdatingBeta = false;
    _updateDetail = null;
    notifyListeners();

    if (err != null) {
      _messages.add(strings.updateBetaFailed(err));
    }
  }

  @override
  void dispose() {
    _eventSub?.cancel();
    _messages.close();
    super.dispose();
  }
}
