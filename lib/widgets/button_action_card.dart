import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/action_catalog.dart';
import '../models/app_config.dart';
import '../theme/app_theme.dart';
import 'gradient_switch.dart';

class ButtonActionCard extends StatefulWidget {
  const ButtonActionCard({
    super.key,
    required this.isVolumeUp,
    required this.config,
    required this.strings,
    required this.onPickSlot,
    required this.onToggleDouble,
    required this.onToggleScreenOffFallback,
  });

  final bool isVolumeUp;
  final AppConfig config;
  final AppStrings strings;
  final ValueChanged<String> onPickSlot;
  final ValueChanged<bool> onToggleDouble;
  final ValueChanged<bool> onToggleScreenOffFallback;

  @override
  State<ButtonActionCard> createState() => _ButtonActionCardState();
}

class _ButtonActionCardState extends State<ButtonActionCard> {
  bool _showScreenOff = false;

  String _slotLabel(String slotKey, String actionId) {
    final extraLabel = widget.config.extraLabels[slotKey];
    if ((actionId == 'launch_other_app' || actionId == 'shortcut') &&
        extraLabel != null &&
        extraLabel.isNotEmpty) {
      return extraLabel;
    }
    return widget.strings.actionLabel(actionId);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final prefix = widget.isVolumeUp ? 'up' : 'down';
    final singleSlot = '${prefix}Single';
    final longSlot = '${prefix}Long';
    final doubleSlot = '${prefix}Double';
    final screenOffSlot = '${prefix}ScreenOff';
    final doubleEnabled = widget.isVolumeUp
        ? widget.config.upDoubleEnabled
        : widget.config.downDoubleEnabled;

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.isVolumeUp ? s.volumeUpActions : s.volumeDownActions,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          // Segmented tab Screen ON | Screen OFF
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: const Color(0xFF0D1422),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: [
                _SegmentTab(
                  label: s.screenOn,
                  selected: !_showScreenOff,
                  onTap: () => setState(() => _showScreenOff = false),
                ),
                _SegmentTab(
                  label: s.screenOff,
                  selected: _showScreenOff,
                  onTap: () => setState(() => _showScreenOff = true),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (!_showScreenOff) ...[
            _ActionRow(
              icon: Icons.volume_up_rounded,
              iconColor: AppColors.cyan,
              title: s.singlePress,
              actionId: widget.config.actionForSlot(singleSlot),
              badgeText: _slotLabel(
                singleSlot,
                widget.config.actionForSlot(singleSlot),
              ),
              badgeColor: AppColors.teal,
              onTap: () => widget.onPickSlot(singleSlot),
            ),
            const Divider(height: 1, color: AppColors.divider),
            _ActionRow(
              icon: Icons.touch_app_rounded,
              iconColor: AppColors.blue,
              title: s.longPress,
              actionId: widget.config.actionForSlot(longSlot),
              badgeText: _slotLabel(
                longSlot,
                widget.config.actionForSlot(longSlot),
              ),
              badgeColor: AppColors.indigo,
              onTap: () => widget.onPickSlot(longSlot),
            ),
            const Divider(height: 1, color: AppColors.divider),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.enableDoublePress,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          s.doublePressWarning,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  GradientSwitch(
                    value: doubleEnabled,
                    usePurpleGradient: !widget.isVolumeUp,
                    onChanged: widget.onToggleDouble,
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.divider),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 180),
              opacity: doubleEnabled ? 1 : 0.42,
              child: _ActionRow(
                icon: Icons.double_arrow_rounded,
                iconColor: AppColors.rose,
                title: s.doublePress,
                actionId: widget.config.actionForSlot(doubleSlot),
                badgeText: _slotLabel(
                  doubleSlot,
                  widget.config.actionForSlot(doubleSlot),
                ),
                badgeColor: AppColors.rose,
                onTap: doubleEnabled
                    ? () => widget.onPickSlot(doubleSlot)
                    : null,
              ),
            ),
          ] else ...[
            _ActionRow(
              icon: Icons.power_settings_new_rounded,
              iconColor: AppColors.violet,
              title: s.screenOffPress,
              actionId: widget.config.actionForSlot(screenOffSlot),
              badgeText: _slotLabel(
                screenOffSlot,
                widget.config.actionForSlot(screenOffSlot),
              ),
              badgeColor: AppColors.violet,
              onTap: () => widget.onPickSlot(screenOffSlot),
            ),
            const Divider(height: 1, color: AppColors.divider),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.screenOffFallback,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          s.screenOffFallbackDesc,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textMuted,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  GradientSwitch(
                    value: widget.config.screenOffFallbackEnabled,
                    onChanged: widget.onToggleScreenOffFallback,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: selected ? const Color(0xFF28344B) : Colors.transparent,
            border: selected
                ? Border.all(color: const Color(0x33FFFFFF))
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected
                  ? AppColors.textPrimary
                  : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.actionId,
    required this.badgeText,
    required this.badgeColor,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String actionId;
  final String badgeText;
  final Color badgeColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final actionDef = ActionCatalog.byId(actionId);
    final effectiveBadgeColor =
        actionId == 'no_action' ? AppColors.textMuted : actionDef.color;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            Icon(
              actionId == 'no_action' ? icon : actionDef.icon,
              size: 19,
              color: actionId == 'no_action' ? iconColor : actionDef.color,
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 165),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: effectiveBadgeColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: effectiveBadgeColor.withValues(alpha: 0.6),
                  ),
                ),
                child: Text(
                  badgeText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color.lerp(effectiveBadgeColor, Colors.white, 0.45),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
