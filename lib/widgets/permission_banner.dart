import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/app_config.dart';
import '../theme/app_theme.dart';

class PermissionBanner extends StatelessWidget {
  const PermissionBanner({
    super.key,
    required this.strings,
    required this.onTap,
  });

  final AppStrings strings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: AppColors.amber.withValues(alpha: 0.12),
          border: Border.all(color: AppColors.amber.withValues(alpha: 0.45)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.accessibility_new_rounded,
              color: AppColors.amber,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.permissionBannerTitle,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    strings.permissionBannerDesc,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.amber,
            ),
          ],
        ),
      ),
    );
  }
}

class PermissionHubSheet extends StatelessWidget {
  const PermissionHubSheet({
    super.key,
    required this.permissions,
    required this.strings,
    required this.onOpenPermission,
  });

  final PermissionStatus permissions;
  final AppStrings strings;
  final ValueChanged<String> onOpenPermission;

  static Future<void> show(
    BuildContext context, {
    required PermissionStatus permissions,
    required AppStrings strings,
    required ValueChanged<String> onOpenPermission,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PermissionHubSheet(
        permissions: permissions,
        strings: strings,
        onOpenPermission: onOpenPermission,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = strings;
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF101827),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.fromBorderSide(BorderSide(color: Color(0x2A22D3EE))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      s.permissionHubTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _PermissionRow(
                title: s.permAccessibility,
                desc: s.permAccessibilityDesc,
                granted: permissions.accessibility,
                strings: s,
                onTap: () => onOpenPermission('accessibility'),
              ),
              _PermissionRow(
                title: s.permWriteSettings,
                desc: s.permWriteSettingsDesc,
                granted: permissions.writeSettings,
                strings: s,
                onTap: () => onOpenPermission('writeSettings'),
              ),
              _PermissionRow(
                title: s.permDnd,
                desc: s.permDndDesc,
                granted: permissions.dnd,
                strings: s,
                onTap: () => onOpenPermission('dnd'),
              ),
              _PermissionRow(
                title: s.permBattery,
                desc: s.permBatteryDesc,
                granted: permissions.battery,
                strings: s,
                onTap: () => onOpenPermission('battery'),
              ),
              _PermissionRow(
                title: s.permNotifications,
                desc: s.permNotificationsDesc,
                granted: permissions.notifications,
                strings: s,
                onTap: () => onOpenPermission('notifications'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.title,
    required this.desc,
    required this.granted,
    required this.strings,
    required this.onTap,
  });

  final String title;
  final String desc;
  final bool granted;
  final AppStrings strings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: granted
              ? AppColors.emerald.withValues(alpha: 0.4)
              : AppColors.cardBorder,
        ),
      ),
      child: Row(
        children: [
          Icon(
            granted ? Icons.check_circle_rounded : Icons.shield_outlined,
            color: granted ? AppColors.emerald : AppColors.cyan,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (granted)
            Text(
              strings.granted,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.emerald,
              ),
            )
          else
            TextButton(
              onPressed: onTap,
              child: Text(
                strings.enable,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cyan,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
