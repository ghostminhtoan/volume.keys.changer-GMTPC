import '../l10n/app_strings.dart';

class AppConfig {
  const AppConfig({
    this.serviceEnabled = false,
    this.bypassVolumeDialog = false,
    this.screenOffFallbackEnabled = false,
    this.locale = AppLocale.en,
    this.vibrateOnPress = true,
    this.vibrationIntensity = 100,
    this.upSingle = 'volume_up',
    this.upLong = 'lock_screen',
    this.upDoubleEnabled = false,
    this.upDouble = 'power_menu',
    this.upScreenOff = 'no_action',
    this.downSingle = 'volume_down',
    this.downLong = 'take_screenshot',
    this.downDoubleEnabled = false,
    this.downDouble = 'power_menu',
    this.downScreenOff = 'no_action',
    this.extras = const {},
    this.extraLabels = const {},
  });

  final bool serviceEnabled;
  final bool bypassVolumeDialog;
  final bool screenOffFallbackEnabled;
  final AppLocale locale;
  final bool vibrateOnPress;
  final int vibrationIntensity;

  final String upSingle;
  final String upLong;
  final bool upDoubleEnabled;
  final String upDouble;
  final String upScreenOff;

  final String downSingle;
  final String downLong;
  final bool downDoubleEnabled;
  final String downDouble;
  final String downScreenOff;

  final Map<String, String> extras;
  final Map<String, String> extraLabels;

  String actionForSlot(String slotKey) => switch (slotKey) {
        'upSingle' => upSingle,
        'upLong' => upLong,
        'upDouble' => upDouble,
        'upScreenOff' => upScreenOff,
        'downSingle' => downSingle,
        'downLong' => downLong,
        'downDouble' => downDouble,
        'downScreenOff' => downScreenOff,
        _ => 'no_action',
      };

  AppConfig copyWith({
    bool? serviceEnabled,
    bool? bypassVolumeDialog,
    bool? screenOffFallbackEnabled,
    AppLocale? locale,
    bool? vibrateOnPress,
    int? vibrationIntensity,
    String? upSingle,
    String? upLong,
    bool? upDoubleEnabled,
    String? upDouble,
    String? upScreenOff,
    String? downSingle,
    String? downLong,
    bool? downDoubleEnabled,
    String? downDouble,
    String? downScreenOff,
    Map<String, String>? extras,
    Map<String, String>? extraLabels,
  }) {
    return AppConfig(
      serviceEnabled: serviceEnabled ?? this.serviceEnabled,
      bypassVolumeDialog: bypassVolumeDialog ?? this.bypassVolumeDialog,
      screenOffFallbackEnabled:
          screenOffFallbackEnabled ?? this.screenOffFallbackEnabled,
      locale: locale ?? this.locale,
      vibrateOnPress: vibrateOnPress ?? this.vibrateOnPress,
      vibrationIntensity: vibrationIntensity ?? this.vibrationIntensity,
      upSingle: upSingle ?? this.upSingle,
      upLong: upLong ?? this.upLong,
      upDoubleEnabled: upDoubleEnabled ?? this.upDoubleEnabled,
      upDouble: upDouble ?? this.upDouble,
      upScreenOff: upScreenOff ?? this.upScreenOff,
      downSingle: downSingle ?? this.downSingle,
      downLong: downLong ?? this.downLong,
      downDoubleEnabled: downDoubleEnabled ?? this.downDoubleEnabled,
      downDouble: downDouble ?? this.downDouble,
      downScreenOff: downScreenOff ?? this.downScreenOff,
      extras: extras ?? this.extras,
      extraLabels: extraLabels ?? this.extraLabels,
    );
  }

  AppConfig withSlotAction(
    String slotKey,
    String actionId, {
    String? extra,
    String? extraLabel,
  }) {
    final nextExtras = Map<String, String>.from(extras);
    final nextLabels = Map<String, String>.from(extraLabels);
    if (extra == null || extra.isEmpty) {
      nextExtras.remove(slotKey);
    } else {
      nextExtras[slotKey] = extra;
    }
    if (extraLabel == null || extraLabel.isEmpty) {
      nextLabels.remove(slotKey);
    } else {
      nextLabels[slotKey] = extraLabel;
    }
    return copyWith(
      upSingle: slotKey == 'upSingle' ? actionId : upSingle,
      upLong: slotKey == 'upLong' ? actionId : upLong,
      upDouble: slotKey == 'upDouble' ? actionId : upDouble,
      upScreenOff: slotKey == 'upScreenOff' ? actionId : upScreenOff,
      downSingle: slotKey == 'downSingle' ? actionId : downSingle,
      downLong: slotKey == 'downLong' ? actionId : downLong,
      downDouble: slotKey == 'downDouble' ? actionId : downDouble,
      downScreenOff: slotKey == 'downScreenOff' ? actionId : downScreenOff,
      extras: nextExtras,
      extraLabels: nextLabels,
    );
  }

  factory AppConfig.fromMap(Map<Object?, Object?> map) {
    final rawExtras = map['extras'] as Map<Object?, Object?>?;
    final rawLabels = map['extraLabels'] as Map<Object?, Object?>?;
    return AppConfig(
      serviceEnabled: (map['serviceEnabled'] as bool?) ?? false,
      bypassVolumeDialog: (map['bypassVolumeDialog'] as bool?) ?? false,
      screenOffFallbackEnabled:
          (map['screenOffFallbackEnabled'] as bool?) ?? false,
      locale: map['locale'] == 'vi' ? AppLocale.vi : AppLocale.en,
      vibrateOnPress: (map['vibrateOnPress'] as bool?) ?? true,
      vibrationIntensity: ((map['vibrationIntensity'] as num?)?.toInt() ?? 100)
          .clamp(0, 100),
      upSingle: (map['upSingle'] as String?) ?? 'volume_up',
      upLong: (map['upLong'] as String?) ?? 'lock_screen',
      upDoubleEnabled: (map['upDoubleEnabled'] as bool?) ?? false,
      upDouble: (map['upDouble'] as String?) ?? 'power_menu',
      upScreenOff: (map['upScreenOff'] as String?) ?? 'no_action',
      downSingle: (map['downSingle'] as String?) ?? 'volume_down',
      downLong: (map['downLong'] as String?) ?? 'take_screenshot',
      downDoubleEnabled: (map['downDoubleEnabled'] as bool?) ?? false,
      downDouble: (map['downDouble'] as String?) ?? 'power_menu',
      downScreenOff: (map['downScreenOff'] as String?) ?? 'no_action',
      extras: {
        if (rawExtras != null)
          for (final e in rawExtras.entries)
            if (e.key is String && e.value is String)
              e.key! as String: e.value! as String,
      },
      extraLabels: {
        if (rawLabels != null)
          for (final e in rawLabels.entries)
            if (e.key is String && e.value is String)
              e.key! as String: e.value! as String,
      },
    );
  }

  Map<String, Object?> toMap() => {
        'serviceEnabled': serviceEnabled,
        'bypassVolumeDialog': bypassVolumeDialog,
        'screenOffFallbackEnabled': screenOffFallbackEnabled,
        'locale': locale == AppLocale.vi ? 'vi' : 'en',
        'vibrateOnPress': vibrateOnPress,
        'vibrationIntensity': vibrationIntensity,
        'upSingle': upSingle,
        'upLong': upLong,
        'upDoubleEnabled': upDoubleEnabled,
        'upDouble': upDouble,
        'upScreenOff': upScreenOff,
        'downSingle': downSingle,
        'downLong': downLong,
        'downDoubleEnabled': downDoubleEnabled,
        'downDouble': downDouble,
        'downScreenOff': downScreenOff,
        'extras': extras,
        'extraLabels': extraLabels,
      };
}

class PermissionStatus {
  const PermissionStatus({
    this.accessibility = false,
    this.accessibilityConnected = false,
    this.writeSettings = false,
    this.dnd = false,
    this.battery = false,
    this.notifications = false,
  });

  final bool accessibility;
  final bool accessibilityConnected;
  final bool writeSettings;
  final bool dnd;
  final bool battery;
  final bool notifications;

  bool get allCoreReady => accessibility;

  factory PermissionStatus.fromMap(Map<Object?, Object?> map) {
    return PermissionStatus(
      accessibility: (map['accessibility'] as bool?) ?? false,
      accessibilityConnected: (map['accessibilityConnected'] as bool?) ?? false,
      writeSettings: (map['writeSettings'] as bool?) ?? false,
      dnd: (map['dnd'] as bool?) ?? false,
      battery: (map['battery'] as bool?) ?? false,
      notifications: (map['notifications'] as bool?) ?? false,
    );
  }
}

class InstalledAppInfo {
  const InstalledAppInfo({
    required this.packageName,
    required this.label,
    required this.iconBase64,
  });

  final String packageName;
  final String label;
  final String iconBase64;

  factory InstalledAppInfo.fromMap(Map<Object?, Object?> map) {
    return InstalledAppInfo(
      packageName: (map['packageName'] as String?) ?? '',
      label: (map['label'] as String?) ?? '',
      iconBase64: (map['iconBase64'] as String?) ?? '',
    );
  }
}

class ShortcutResult {
  const ShortcutResult({required this.uri, required this.label});

  final String uri;
  final String label;
}
