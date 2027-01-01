import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/action_picker_sheet.dart';
import '../widgets/app_picker_sheet.dart';
import '../widgets/button_action_card.dart';
import '../widgets/gradient_switch.dart';
import '../widgets/permission_banner.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  StreamSubscription<String>? _messageSub;
  double? _draggingVibration;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _messageSub = widget.controller.messages.listen((message) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.controller.refreshPermissions();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _messageSub?.cancel();
    super.dispose();
  }

  Future<void> _handlePickSlot(String slotKey) async {
    final controller = widget.controller;
    final currentAction = controller.config.actionForSlot(slotKey);
    final chosen = await ActionPickerSheet.show(
      context,
      initialActionId: currentAction,
      strings: controller.strings,
    );
    if (chosen == null || !mounted) return;

    if (chosen == 'launch_other_app') {
      final app = await AppPickerSheet.show(
        context,
        loader: controller.loadInstalledApps,
        strings: controller.strings,
      );
      if (app == null || !mounted) return;
      await controller.setSlotAction(
        slotKey,
        chosen,
        extra: app.packageName,
        extraLabel: app.label,
      );
      return;
    }

    if (chosen == 'shortcut') {
      final shortcut = await controller.pickShortcut();
      if (shortcut == null || !mounted) return;
      await controller.setSlotAction(
        slotKey,
        chosen,
        extra: shortcut.uri,
        extraLabel: shortcut.label,
      );
      return;
    }

    await controller.setSlotAction(slotKey, chosen);
  }

  Future<void> _confirmReset() async {
    final s = widget.controller.strings;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          s.resetConfirmTitle,
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          s.resetConfirmBody,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              s.cancel,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              s.apply,
              style: const TextStyle(
                color: AppColors.cyan,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (ok == true) {
      await widget.controller.resetToDefault();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final cfg = ctrl.config;
        final s = ctrl.strings;

        return Scaffold(
          body: Stack(
            children: [
              // Ambient deep gradient + subtle cyan/violet radial glows
              const DecoratedBox(
                decoration: BoxDecoration(gradient: AppColors.bgGradient),
                child: SizedBox.expand(),
              ),
              Positioned(
                top: -80,
                left: -90,
                child: _AmbientGlow(
                  color: AppColors.cyan.withValues(alpha: 0.14),
                  size: 260,
                ),
              ),
              Positioned(
                bottom: -100,
                right: -90,
                child: _AmbientGlow(
                  color: AppColors.violet.withValues(alpha: 0.16),
                  size: 300,
                ),
              ),
              SafeArea(
                child: ctrl.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: AppColors.cyan),
                      )
                    : ctrl.loadError != null
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    color: AppColors.rose,
                                    size: 40,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    ctrl.loadError!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  ElevatedButton(
                                    onPressed: ctrl.init,
                                    child: Text(s.retry),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : Column(
                            children: [
                              _buildHeader(ctrl, s),
                              Expanded(
                                child: SingleChildScrollView(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 6, 16, 22),
                                  child: Column(
                                    children: [
                                      if (!ctrl.permissions.accessibility)
                                        PermissionBanner(
                                          strings: s,
                                          onTap: () => PermissionHubSheet.show(
                                            context,
                                            permissions: ctrl.permissions,
                                            strings: s,
                                            onOpenPermission:
                                                ctrl.openPermission,
                                          ),
                                        ),
                                      // Bypass Card
                                      GlassCard(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              s.bypassTitle,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        s.bypassVolumeDialog,
                                                        style: const TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color: AppColors
                                                              .textPrimary,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 3),
                                                      Text(
                                                        s.bypassVolumeDialogDesc,
                                                        style: const TextStyle(
                                                          fontSize: 11.5,
                                                          color: AppColors
                                                              .textSecondary,
                                                          height: 1.3,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                GradientSwitch(
                                                  value: cfg.bypassVolumeDialog,
                                                  onChanged: ctrl
                                                      .setBypassVolumeDialog,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      // Volume Up Actions Card
                                      ButtonActionCard(
                                        isVolumeUp: true,
                                        config: cfg,
                                        strings: s,
                                        onPickSlot: _handlePickSlot,
                                        onToggleDouble: (v) =>
                                            ctrl.setDoubleEnabled(
                                          isUp: true,
                                          value: v,
                                        ),
                                        onToggleScreenOffFallback:
                                            ctrl.setScreenOffFallback,
                                      ),
                                      const SizedBox(height: 14),
                                      // Volume Down Actions Card
                                      ButtonActionCard(
                                        isVolumeUp: false,
                                        config: cfg,
                                        strings: s,
                                        onPickSlot: _handlePickSlot,
                                        onToggleDouble: (v) =>
                                            ctrl.setDoubleEnabled(
                                          isUp: false,
                                          value: v,
                                        ),
                                        onToggleScreenOffFallback:
                                            ctrl.setScreenOffFallback,
                                      ),
                                      const SizedBox(height: 14),
                                      // Haptic & Vibration Card
                                      _buildHapticCard(ctrl, s),
                                      const SizedBox(height: 16),
                                      // Update Beta + Reset to Default footer
                                      _buildUpdateBetaButton(ctrl, s),
                                      const SizedBox(height: 10),
                                      _buildResetButton(s),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(AppController ctrl, AppStrings s) {
    final cfg = ctrl.config;
    final pausedSec = ctrl.pausedRemainingSec;
    final String statusText;
    final Color statusColor;
    if (pausedSec > 0) {
      statusText = s.servicePausedCountdown(pausedSec);
      statusColor = AppColors.amber;
    } else if (ctrl.isEffectivelyActive) {
      statusText = s.serviceActive;
      statusColor = AppColors.cyan;
    } else if (cfg.serviceEnabled && !ctrl.permissions.accessibility) {
      statusText = s.serviceNeedsPermission;
      statusColor = AppColors.amber;
    } else {
      statusText = s.servicePaused;
      statusColor = AppColors.textMuted;
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          const AppLogoMark(size: 38),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.appTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Text(
                      'GMTPC',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.0,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _LanguagePill(
                      locale: cfg.locale,
                      onChanged: ctrl.setLocale,
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => PermissionHubSheet.show(
                        context,
                        permissions: ctrl.permissions,
                        strings: s,
                        onOpenPermission: ctrl.openPermission,
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(2),
                        child: Icon(
                          Icons.shield_outlined,
                          size: 15,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              GradientSwitch(
                value: cfg.serviceEnabled,
                onChanged: ctrl.setServiceEnabled,
              ),
              const SizedBox(height: 4),
              Text(
                statusText,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: statusColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHapticCard(AppController ctrl, AppStrings s) {
    final cfg = ctrl.config;
    final sliderVal =
        (_draggingVibration ?? cfg.vibrationIntensity.toDouble()).clamp(0.0, 100.0);
    final enabled = cfg.vibrateOnPress;

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.hapticTitle,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.vibration_rounded,
                size: 18,
                color: enabled ? AppColors.cyan : AppColors.textMuted,
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 6,
                    trackShape: GradientSliderTrackShape(enabled: enabled),
                    thumbColor:
                        enabled ? const Color(0xFFA78BFA) : AppColors.textMuted,
                    overlayColor: AppColors.violet.withValues(alpha: 0.18),
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 9),
                  ),
                  child: Slider(
                    min: 0,
                    max: 100,
                    value: sliderVal,
                    onChanged: enabled
                        ? (v) => setState(() => _draggingVibration = v)
                        : null,
                    onChangeEnd: enabled
                        ? (v) {
                            setState(() => _draggingVibration = null);
                            ctrl.setVibrationIntensity(v.round(), test: true);
                          }
                        : null,
                  ),
                ),
              ),
              SizedBox(
                width: 40,
                child: Text(
                  '${sliderVal.round()}%',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: enabled
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.sensors_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  s.vibrateOnPress,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              VibrationWaveGraphic(active: enabled),
              const SizedBox(width: 10),
              GradientSwitch(
                value: enabled,
                onChanged: ctrl.setVibrateOnPress,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUpdateBetaButton(AppController ctrl, AppStrings s) {
    final updating = ctrl.isUpdatingBeta;
    return Tooltip(
      message: s.updateBetaTooltip,
      child: GestureDetector(
        onTap: updating ? null : ctrl.startBetaUpdate,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            gradient: updating ? null : AppColors.accentGradient,
            color: updating ? AppColors.cardElevated : null,
            borderRadius: BorderRadius.circular(14),
            border: updating ? Border.all(color: AppColors.cyan) : null,
            boxShadow: updating
                ? null
                : [
                    BoxShadow(
                      color: AppColors.violet.withValues(alpha: 0.28),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    updating
                        ? Icons.downloading_rounded
                        : Icons.system_update_alt_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      updating
                          ? (ctrl.updateDetail ?? s.updateBeta)
                          : s.updateBeta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              if (updating) ...[
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: ctrl.updateProgress.clamp(0.0, 1.0),
                    minHeight: 4,
                    backgroundColor: const Color(0xFF283244),
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(AppColors.cyan),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResetButton(AppStrings s) {
    return GestureDetector(
      onTap: _confirmReset,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(1.4),
        decoration: BoxDecoration(
          gradient: AppColors.accentGradient,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Container(
          height: 46,
          decoration: BoxDecoration(
            color: AppColors.bgMid,
            borderRadius: BorderRadius.circular(12.6),
          ),
          alignment: Alignment.center,
          child: Text(
            s.resetToDefault,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguagePill extends StatelessWidget {
  const _LanguagePill({required this.locale, required this.onChanged});

  final AppLocale locale;
  final ValueChanged<AppLocale> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(1.5),
      decoration: BoxDecoration(
        color: const Color(0xFF151E30),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _langItem('EN', locale == AppLocale.en, () => onChanged(AppLocale.en)),
          _langItem('VI', locale == AppLocale.vi, () => onChanged(AppLocale.vi)),
        ],
      ),
    );
  }

  Widget _langItem(String text, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
        decoration: BoxDecoration(
          gradient: active ? AppColors.accentGradient : null,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _AmbientGlow extends StatelessWidget {
  const _AmbientGlow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, Colors.transparent],
          ),
        ),
      ),
    );
  }
}
