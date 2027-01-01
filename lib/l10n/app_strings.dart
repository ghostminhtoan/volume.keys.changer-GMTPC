enum AppLocale { en, vi }

class AppStrings {
  const AppStrings(this.locale);

  final AppLocale locale;
  bool get isVi => locale == AppLocale.vi;

  String get appTitle => 'Volume Keys Changer';
  String get serviceActive => isVi ? 'ĐANG HOẠT ĐỘNG' : 'SERVICE ACTIVE';
  String get servicePaused => isVi ? 'ĐÃ TẠM TẮT' : 'SERVICE PAUSED';
  String servicePausedCountdown(int sec) =>
      isVi ? 'TẠM DỪNG (${sec}s)' : 'PAUSED (${sec}s)';
  String get serviceNeedsPermission => isVi ? 'CẦN CẤP QUYỀN' : 'NEEDS ACCESS';

  String get bypassTitle => isVi ? 'Bỏ qua (Bypass)' : 'Bypass';
  String get bypassVolumeDialog =>
      isVi ? 'Bỏ qua hộp thoại âm lượng' : 'Bypass Volume Dialog';
  String get bypassVolumeDialogDesc => isVi
      ? 'Tạm tắt ứng dụng khi thanh âm lượng đang hiển thị để bạn chỉnh âm lượng dễ dàng.'
      : 'Disable application while volume dialog is showing. So you can adjust volume easily.';

  String get volumeUpActions =>
      isVi ? 'Hành động phím Tăng âm' : 'Volume Up Actions';
  String get volumeDownActions =>
      isVi ? 'Hành động phím Giảm âm' : 'Volume Down Actions';
  String get screenOn => isVi ? 'Màn hình BẬT' : 'Screen ON';
  String get screenOff => isVi ? 'Màn hình TẮT' : 'Screen OFF';
  String get singlePress => isVi ? 'Nhấn đơn' : 'Single Press';
  String get longPress => isVi ? 'Nhấn giữ' : 'Long Press';
  String get enableDoublePress =>
      isVi ? 'Bật nhấn đúp' : 'Enable Double Press';
  String get doublePressWarning => isVi
      ? 'Tùy chọn này làm chậm việc nhận diện nhấn đơn'
      : 'This option slows down detecting Single Press';
  String get doublePress => isVi ? 'Nhấn đúp' : 'Double Press';
  String get screenOffPress => isVi ? 'Nhấn khi tắt màn hình' : 'Press Action';
  String get screenOffFallback =>
      isVi ? 'Chế độ giữ lắng nghe khi tắt màn' : 'Screen OFF Fallback Service';
  String get screenOffFallbackDesc => isVi
      ? 'Dùng dịch vụ nền MediaSession để hỗ trợ thêm các dòng máy chặn phím khi tắt màn.'
      : 'Uses a MediaSession foreground service to improve key detection when screen is off.';

  String get hapticTitle => isVi ? 'Rung & Phản hồi' : 'Haptic & Vibration';
  String get vibrateOnPress => isVi ? 'Rung khi nhấn phím' : 'Vibrate on Press';
  String get resetToDefault =>
      isVi ? 'Khôi phục mặc định' : 'Reset to Default';
  String get resetConfirmTitle =>
      isVi ? 'Khôi phục cấu hình mặc định?' : 'Reset to default settings?';
  String get resetConfirmBody => isVi
      ? 'Toàn bộ phím tắt Tăng/Giảm âm và tùy chọn rung sẽ trở về ban đầu.'
      : 'All Volume Up/Down mappings and vibration settings will be restored.';
  String get resetDone =>
      isVi ? 'Đã khôi phục mặc định.' : 'Settings reset to default.';
  String get updateBeta => isVi ? 'Cập nhật Beta' : 'Update Beta';
  String get updateBetaTooltip => isVi
      ? 'Tải và cài đặt bản beta mới nhất từ GitHub Release (beta-flutter)'
      : 'Download and install latest beta APK from GitHub Release (beta-flutter)';
  String updateBetaFailed(String err) =>
      isVi ? 'Cập nhật beta thất bại: $err' : 'Beta update failed: $err';

  String get chooseAction => isVi ? 'Chọn hành động' : 'Choose Action';
  String get cancel => isVi ? 'HỦY' : 'CANCEL';
  String get apply => isVi ? 'ÁP DỤNG' : 'APPLY';
  String get retry => isVi ? 'THỬ LẠI' : 'RETRY';
  String get close => isVi ? 'ĐÓNG' : 'CLOSE';
  String get enable => isVi ? 'CẤP QUYỀN' : 'GRANT';
  String get granted => isVi ? 'ĐÃ CẤP' : 'GRANTED';

  String get pickAppTitle => isVi ? 'Chọn ứng dụng' : 'Select Application';
  String get loadingApps =>
      isVi ? 'Đang tải danh sách ứng dụng...' : 'Loading installed apps...';
  String get emptyApps =>
      isVi ? 'Không tìm thấy ứng dụng nào.' : 'No launchable apps found.';
  String get errorApps =>
      isVi ? 'Không thể tải danh sách ứng dụng.' : 'Failed to load apps.';

  String get permissionBannerTitle =>
      isVi ? 'Cần bật dịch vụ Trợ năng' : 'Accessibility permission required';
  String get permissionBannerDesc => isVi
      ? 'Bật quyền Trợ năng để ứng dụng có thể bắt và thay đổi chức năng phím âm lượng.'
      : 'Enable Accessibility Service so volume buttons can trigger your actions.';
  String get permissionHubTitle =>
      isVi ? 'Quản lý quyền hệ thống' : 'System Permissions';
  String get permAccessibility =>
      isVi ? 'Dịch vụ Trợ năng (Bắt buộc)' : 'Accessibility Service (Required)';
  String get permAccessibilityDesc => isVi
      ? 'Bắt phím cứng âm lượng và chạy các thao tác hệ thống.'
      : 'Intercept volume hardware keys and perform global actions.';
  String get permWriteSettings =>
      isVi ? 'Sửa cài đặt hệ thống' : 'Modify System Settings';
  String get permWriteSettingsDesc => isVi
      ? 'Cần cho độ sáng và tự động xoay màn hình.'
      : 'Required for brightness and screen rotation actions.';
  String get permDnd =>
      isVi ? 'Truy cập Không làm phiền (DND)' : 'Do Not Disturb Access';
  String get permDndDesc => isVi
      ? 'Cần cho hành động bật/tắt chế độ DND.'
      : 'Required to toggle Do Not Disturb mode.';
  String get permBattery =>
      isVi ? 'Bỏ qua tối ưu pin' : 'Ignore Battery Optimization';
  String get permBatteryDesc => isVi
      ? 'Giữ dịch vụ ổn định, không bị hệ thống tắt ngầm.'
      : 'Keeps the key remapping service reliable in the background.';
  String get permNotifications =>
      isVi ? 'Quyền thông báo' : 'Post Notifications';
  String get permNotificationsDesc => isVi
      ? 'Hiển thị thông báo nền khi bật chế độ Screen OFF Fallback.'
      : 'Shows persistent status when Screen OFF Fallback is enabled.';

  String get badgeLimitedPanel => isVi ? 'Bảng nhanh' : 'Quick panel';
  String get badgeFallback => isVi ? 'Hỗ trợ giới hạn' : 'Limited';

  String categoryLabel(String categoryId) {
    return switch (categoryId) {
      'actions' => isVi ? 'Hành động' : 'Actions',
      'system' => isVi ? 'Hệ thống' : 'System',
      'media' => isVi ? 'Đa phương tiện' : 'Media',
      'application' => isVi ? 'Ứng dụng' : 'Application',
      'navigation' => isVi ? 'Điều hướng' : 'Navigation',
      _ => categoryId,
    };
  }

  String actionLabel(String actionId) {
    if (isVi) {
      return switch (actionId) {
        // Actions (14)
        'no_action' => 'Không làm gì',
        'back' => 'Quay lại',
        'home' => 'Trang chủ',
        'recents' => 'Đa nhiệm (Gần đây)',
        'launch_camera' => 'Mở camera',
        'lock_screen' => 'Khóa màn hình',
        'take_screenshot' => 'Chụp màn hình',
        'launch_settings' => 'Mở cài đặt',
        'split_screen' => 'Chia đôi màn hình',
        'voice_command' => 'Lệnh giọng nói',
        'power_menu' => 'Menu nguồn',
        'web_search' => 'Tìm kiếm web',
        'launch_dialer' => 'Mở bàn phím gọi',
        'launch_web_browser' => 'Mở trình duyệt web',
        // System (19)
        'toggle_wifi' => 'Bật/tắt Wi-Fi',
        'toggle_bluetooth' => 'Bật/tắt Bluetooth',
        'toggle_dnd' => 'Bật/tắt Không làm phiền',
        'toggle_flashlight' => 'Bật/tắt đèn pin',
        'toggle_auto_rotate' => 'Bật/tắt tự xoay màn hình',
        'toggle_portrait_landscape_right' => 'Xoay Dọc / Ngang (Phải)',
        'toggle_portrait_landscape_left' => 'Xoay Dọc / Ngang (Trái)',
        'toggle_auto_brightness' => 'Bật/tắt độ sáng tự động',
        'brightness_inc' => 'Tăng độ sáng +',
        'brightness_inc_2x' => 'Tăng độ sáng ++ (2x)',
        'brightness_dec' => 'Giảm độ sáng -',
        'brightness_dec_2x' => 'Giảm độ sáng -- (2x)',
        'brightness_0' => 'Độ sáng 0%',
        'brightness_25' => 'Độ sáng 25%',
        'brightness_50' => 'Độ sáng 50%',
        'brightness_75' => 'Độ sáng 75%',
        'brightness_100' => 'Độ sáng 100%',
        'toggle_notification_panel' => 'Bật/tắt thanh thông báo',
        'toggle_quick_settings_panel' => 'Bật/tắt cài đặt nhanh',
        // Media (6)
        'open_volume_control' => 'Mở bảng âm lượng',
        'volume_up' => 'Tăng âm lượng',
        'volume_down' => 'Giảm âm lượng',
        'next_track' => 'Bài tiếp theo',
        'previous_track' => 'Bài trước đó',
        'toggle_play_pause' => 'Phát / Tạm dừng',
        // Application (4)
        'launch_this_app' => 'Mở ứng dụng này',
        'launch_other_app' => 'Mở ứng dụng khác',
        'shortcut' => 'Lối tắt (Shortcut)',
        'pause_10s' => 'Tạm tắt ứng dụng 10 giây',
        // Navigation (5)
        'dpad_up' => 'D-Pad Lên',
        'dpad_down' => 'D-Pad Xuống',
        'dpad_left' => 'D-Pad Trái',
        'dpad_right' => 'D-Pad Phải',
        'dpad_center' => 'D-Pad Giữa (OK)',
        _ => actionId,
      };
    }
    return switch (actionId) {
      // Actions (14)
      'no_action' => 'No action',
      'back' => 'Back',
      'home' => 'Home',
      'recents' => 'Recents',
      'launch_camera' => 'Launch Camera',
      'lock_screen' => 'Lock Screen',
      'take_screenshot' => 'Take Screenshot',
      'launch_settings' => 'Launch Settings',
      'split_screen' => 'Split Screen',
      'voice_command' => 'Voice Command',
      'power_menu' => 'Power Menu',
      'web_search' => 'Web Search',
      'launch_dialer' => 'Launch Dialer',
      'launch_web_browser' => 'Launch Web Browser',
      // System (19)
      'toggle_wifi' => 'Toggle Wi-Fi',
      'toggle_bluetooth' => 'Toggle Bluetooth',
      'toggle_dnd' => 'Toggle DND (Do not disturb)',
      'toggle_flashlight' => 'Toggle Flashlight',
      'toggle_auto_rotate' => 'Toggle Auto rotate',
      'toggle_portrait_landscape_right' => 'Portrait/Landscape (Right)',
      'toggle_portrait_landscape_left' => 'Portrait/Landscape (Left)',
      'toggle_auto_brightness' => 'Toggle Auto Brightness',
      'brightness_inc' => 'Increase Brightness +',
      'brightness_inc_2x' => 'Increase Brightness ++ (2x)',
      'brightness_dec' => 'Decrease Brightness -',
      'brightness_dec_2x' => 'Decrease Brightness -- (2x)',
      'brightness_0' => 'Brightness 0%',
      'brightness_25' => 'Brightness 25%',
      'brightness_50' => 'Brightness 50%',
      'brightness_75' => 'Brightness 75%',
      'brightness_100' => 'Brightness 100%',
      'toggle_notification_panel' => 'Toggle notification panel',
      'toggle_quick_settings_panel' => 'Toggle quick setting panel',
      // Media (6)
      'open_volume_control' => 'Open volume control',
      'volume_up' => 'Volume Up',
      'volume_down' => 'Volume Down',
      'next_track' => 'Next Track',
      'previous_track' => 'Previous Track',
      'toggle_play_pause' => 'Media: Play/Pause',
      // Application (4)
      'launch_this_app' => 'Launch this application',
      'launch_other_app' => 'Launch App',
      'shortcut' => 'Shortcut',
      'pause_10s' => 'Switch off app for 10 Secs',
      // Navigation (5)
      'dpad_up' => 'D-Pad Up',
      'dpad_down' => 'D-Pad Down',
      'dpad_left' => 'D-Pad Left',
      'dpad_right' => 'D-Pad Right',
      'dpad_center' => 'D-Pad Center (OK)',
      _ => actionId,
    };
  }
}
