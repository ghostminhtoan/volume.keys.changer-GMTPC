import 'package:material_ui/material_ui.dart';

class ActionCategory {
  const ActionCategory({
    required this.id,
    required this.icon,
  });

  final String id;
  final IconData icon;
}

enum ActionLimitation { none, quickPanel, dpadFallback }

class ActionDefinition {
  const ActionDefinition({
    required this.id,
    required this.categoryId,
    required this.icon,
    required this.color,
    this.limitation = ActionLimitation.none,
  });

  final String id;
  final String categoryId;
  final IconData icon;
  final Color color;
  final ActionLimitation limitation;
}

abstract final class ActionCatalog {
  static const categories = <ActionCategory>[
    ActionCategory(id: 'actions', icon: Icons.bolt_rounded),
    ActionCategory(id: 'system', icon: Icons.settings_suggest_rounded),
    ActionCategory(id: 'media', icon: Icons.music_note_rounded),
    ActionCategory(id: 'application', icon: Icons.grid_view_rounded),
    ActionCategory(id: 'navigation', icon: Icons.near_me_rounded),
  ];

  // Exact 48 actions from reference images 2-6:
  // Actions (14) + System (19) + Media (6) + Application (4) + Navigation (5)
  static const all = <ActionDefinition>[
    // Actions (14)
    ActionDefinition(
      id: 'no_action',
      categoryId: 'actions',
      icon: Icons.block_rounded,
      color: Color(0xFF64748B),
    ),
    ActionDefinition(
      id: 'back',
      categoryId: 'actions',
      icon: Icons.arrow_back_rounded,
      color: Color(0xFF38BDF8),
    ),
    ActionDefinition(
      id: 'home',
      categoryId: 'actions',
      icon: Icons.home_rounded,
      color: Color(0xFF3B82F6),
    ),
    ActionDefinition(
      id: 'recents',
      categoryId: 'actions',
      icon: Icons.layers_rounded,
      color: Color(0xFF6366F1),
    ),
    ActionDefinition(
      id: 'launch_camera',
      categoryId: 'actions',
      icon: Icons.camera_alt_rounded,
      color: Color(0xFFFB7185),
    ),
    ActionDefinition(
      id: 'lock_screen',
      categoryId: 'actions',
      icon: Icons.lock_rounded,
      color: Color(0xFF3B82F6),
    ),
    ActionDefinition(
      id: 'take_screenshot',
      categoryId: 'actions',
      icon: Icons.screenshot_rounded,
      color: Color(0xFF8B5CF6),
    ),
    ActionDefinition(
      id: 'launch_settings',
      categoryId: 'actions',
      icon: Icons.settings_rounded,
      color: Color(0xFF14B8A6),
    ),
    ActionDefinition(
      id: 'split_screen',
      categoryId: 'actions',
      icon: Icons.splitscreen_rounded,
      color: Color(0xFF0EA5E9),
    ),
    ActionDefinition(
      id: 'voice_command',
      categoryId: 'actions',
      icon: Icons.mic_rounded,
      color: Color(0xFF6366F1),
    ),
    ActionDefinition(
      id: 'power_menu',
      categoryId: 'actions',
      icon: Icons.power_settings_new_rounded,
      color: Color(0xFFEF4444),
    ),
    ActionDefinition(
      id: 'web_search',
      categoryId: 'actions',
      icon: Icons.search_rounded,
      color: Color(0xFF22D3EE),
    ),
    ActionDefinition(
      id: 'launch_dialer',
      categoryId: 'actions',
      icon: Icons.phone_rounded,
      color: Color(0xFF10B981),
    ),
    ActionDefinition(
      id: 'launch_web_browser',
      categoryId: 'actions',
      icon: Icons.language_rounded,
      color: Color(0xFF06B6D4),
    ),

    // System (19)
    ActionDefinition(
      id: 'toggle_wifi',
      categoryId: 'system',
      icon: Icons.wifi_rounded,
      color: Color(0xFF0EA5E9),
      limitation: ActionLimitation.quickPanel,
    ),
    ActionDefinition(
      id: 'toggle_bluetooth',
      categoryId: 'system',
      icon: Icons.bluetooth_rounded,
      color: Color(0xFF3B82F6),
      limitation: ActionLimitation.quickPanel,
    ),
    ActionDefinition(
      id: 'toggle_dnd',
      categoryId: 'system',
      icon: Icons.do_not_disturb_on_rounded,
      color: Color(0xFF6366F1),
    ),
    ActionDefinition(
      id: 'toggle_flashlight',
      categoryId: 'system',
      icon: Icons.flashlight_on_rounded,
      color: Color(0xFFF59E0B),
    ),
    ActionDefinition(
      id: 'toggle_auto_rotate',
      categoryId: 'system',
      icon: Icons.screen_rotation_rounded,
      color: Color(0xFF14B8A6),
    ),
    ActionDefinition(
      id: 'toggle_portrait_landscape_right',
      categoryId: 'system',
      icon: Icons.rotate_right_rounded,
      color: Color(0xFF06B6D4),
    ),
    ActionDefinition(
      id: 'toggle_portrait_landscape_left',
      categoryId: 'system',
      icon: Icons.rotate_left_rounded,
      color: Color(0xFF06B6D4),
    ),
    ActionDefinition(
      id: 'toggle_auto_brightness',
      categoryId: 'system',
      icon: Icons.brightness_auto_rounded,
      color: Color(0xFFFBBF24),
    ),
    ActionDefinition(
      id: 'brightness_inc',
      categoryId: 'system',
      icon: Icons.brightness_high_rounded,
      color: Color(0xFFF59E0B),
    ),
    ActionDefinition(
      id: 'brightness_inc_2x',
      categoryId: 'system',
      icon: Icons.wb_sunny_rounded,
      color: Color(0xFFFB923C),
    ),
    ActionDefinition(
      id: 'brightness_dec',
      categoryId: 'system',
      icon: Icons.brightness_low_rounded,
      color: Color(0xFF94A3B8),
    ),
    ActionDefinition(
      id: 'brightness_dec_2x',
      categoryId: 'system',
      icon: Icons.brightness_2_rounded,
      color: Color(0xFF64748B),
    ),
    ActionDefinition(
      id: 'brightness_0',
      categoryId: 'system',
      icon: Icons.brightness_1_outlined,
      color: Color(0xFF475569),
    ),
    ActionDefinition(
      id: 'brightness_25',
      categoryId: 'system',
      icon: Icons.brightness_3_rounded,
      color: Color(0xFF64748B),
    ),
    ActionDefinition(
      id: 'brightness_50',
      categoryId: 'system',
      icon: Icons.brightness_medium_rounded,
      color: Color(0xFF94A3B8),
    ),
    ActionDefinition(
      id: 'brightness_75',
      categoryId: 'system',
      icon: Icons.brightness_6_rounded,
      color: Color(0xFFFBBF24),
    ),
    ActionDefinition(
      id: 'brightness_100',
      categoryId: 'system',
      icon: Icons.brightness_7_rounded,
      color: Color(0xFFF59E0B),
    ),
    ActionDefinition(
      id: 'toggle_notification_panel',
      categoryId: 'system',
      icon: Icons.notifications_rounded,
      color: Color(0xFF8B5CF6),
    ),
    ActionDefinition(
      id: 'toggle_quick_settings_panel',
      categoryId: 'system',
      icon: Icons.tune_rounded,
      color: Color(0xFF22D3EE),
    ),

    // Media (6)
    ActionDefinition(
      id: 'open_volume_control',
      categoryId: 'media',
      icon: Icons.volume_mute_rounded,
      color: Color(0xFF22D3EE),
    ),
    ActionDefinition(
      id: 'volume_up',
      categoryId: 'media',
      icon: Icons.volume_up_rounded,
      color: Color(0xFF14B8A6),
    ),
    ActionDefinition(
      id: 'volume_down',
      categoryId: 'media',
      icon: Icons.volume_down_rounded,
      color: Color(0xFF0EA5E9),
    ),
    ActionDefinition(
      id: 'next_track',
      categoryId: 'media',
      icon: Icons.skip_next_rounded,
      color: Color(0xFF10B981),
    ),
    ActionDefinition(
      id: 'previous_track',
      categoryId: 'media',
      icon: Icons.skip_previous_rounded,
      color: Color(0xFF10B981),
    ),
    ActionDefinition(
      id: 'toggle_play_pause',
      categoryId: 'media',
      icon: Icons.play_arrow_rounded,
      color: Color(0xFF10B981),
    ),

    // Application (4)
    ActionDefinition(
      id: 'launch_this_app',
      categoryId: 'application',
      icon: Icons.download_rounded,
      color: Color(0xFF22D3EE),
    ),
    ActionDefinition(
      id: 'launch_other_app',
      categoryId: 'application',
      icon: Icons.apps_rounded,
      color: Color(0xFFA855F7),
    ),
    ActionDefinition(
      id: 'shortcut',
      categoryId: 'application',
      icon: Icons.shortcut_rounded,
      color: Color(0xFF8B5CF6),
    ),
    ActionDefinition(
      id: 'pause_10s',
      categoryId: 'application',
      icon: Icons.timer_10_rounded,
      color: Color(0xFFF43F5E),
    ),

    // Navigation (5)
    ActionDefinition(
      id: 'dpad_up',
      categoryId: 'navigation',
      icon: Icons.arrow_upward_rounded,
      color: Color(0xFF6366F1),
      limitation: ActionLimitation.dpadFallback,
    ),
    ActionDefinition(
      id: 'dpad_down',
      categoryId: 'navigation',
      icon: Icons.arrow_downward_rounded,
      color: Color(0xFF6366F1),
      limitation: ActionLimitation.dpadFallback,
    ),
    ActionDefinition(
      id: 'dpad_left',
      categoryId: 'navigation',
      icon: Icons.arrow_back_rounded,
      color: Color(0xFF8B5CF6),
      limitation: ActionLimitation.dpadFallback,
    ),
    ActionDefinition(
      id: 'dpad_right',
      categoryId: 'navigation',
      icon: Icons.arrow_forward_rounded,
      color: Color(0xFF8B5CF6),
      limitation: ActionLimitation.dpadFallback,
    ),
    ActionDefinition(
      id: 'dpad_center',
      categoryId: 'navigation',
      icon: Icons.radio_button_checked_rounded,
      color: Color(0xFF22D3EE),
      limitation: ActionLimitation.dpadFallback,
    ),
  ];

  static final Map<String, ActionDefinition> _byId = {
    for (final a in all) a.id: a,
  };

  static ActionDefinition byId(String id) =>
      _byId[id] ?? all.first;

  static List<ActionDefinition> byCategory(String categoryId) =>
      all.where((a) => a.categoryId == categoryId).toList(growable: false);
}
