import 'dart:async';

// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/molecules/info_popup.dart';
import '../../design_system/molecules/settings_header.dart';
import '../../design_system/buttons/app_button.dart';
import '../../design_system/typography/app_text.dart';
import '../../design_system/foundation/app_background.dart';

/// Which notice of the plan change the screen shows.
enum PlanNotice { upgrade, downgrade, updated }

/// Frames 519:3572 (upgrade), 519:3600 (downgrade) and 604:1938 (updated).
///
/// The header sits at 12/30, the notice is 281 wide at 55/298 (299 for the
/// downgrade) and the 187x56 action is at 102/490 (491). The downgrade answers
/// with "Смена тарифа запланирована", the updated frame with "Тариф изменен"
/// after its 1.5 s timeout.
class PlanChangeNoticeScreen extends StatefulWidget {
  const PlanChangeNoticeScreen({super.key, required this.notice,
      this.onBack, this.onConfirm, this.onDone});
  final PlanNotice notice;
  final VoidCallback? onBack, onConfirm;
  /// Closes the result popup.
  final VoidCallback? onDone;

  static const upgradeText = 'Новый тариф начнется прямо сейчас.\n'
      'Дополнительно спишется [сумма] \nза оставшиеся дни';
  static const downgradeText = 'Новый тариф начнется [дата следующего периода]. '
      'До этого дня действует текущий тариф';
  static const confirmLabel = 'Подтвердить';

  static const scheduledTitle = 'Смена тарифа\nзапланирована';
  static const updatedTitle = 'Тариф изменен';
  static const updatedDelay = Duration(milliseconds: 1500);

  @override
  State<PlanChangeNoticeScreen> createState() => _PlanChangeNoticeScreenState();
}

class _PlanChangeNoticeScreenState extends State<PlanChangeNoticeScreen> {
  bool _popup = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.notice == PlanNotice.updated) {
      _timer = Timer(PlanChangeNoticeScreen.updatedDelay,
          () => mounted ? setState(() => _popup = true) : null);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _confirm() {
    if (widget.notice == PlanNotice.downgrade) {
      setState(() => _popup = true);
      return;
    }
    widget.onConfirm?.call();
  }

  @override
  Widget build(BuildContext context) {
    final upgrade = widget.notice == PlanNotice.upgrade ||
        widget.notice == PlanNotice.updated;
    return Scaffold(
      body: AppBackground(child: SizedBox(height: 844, child: Stack(children: [
          Positioned(left: 12, top: 30, child: SettingsHeader(
              onTap: widget.onBack,
              buttonKey: Key(switch (widget.notice) {
                PlanNotice.upgrade => 'upgrade-back',
                PlanNotice.downgrade => 'downgrade-back',
                PlanNotice.updated => 'updated-back',
              }))),
          // Frame: 281x160 notice at 55/298 (upgrade, updated) or 55/299.
          Positioned(left: 55, top: upgrade ? 298 : 299, child: SizedBox(width: 281,
            child: AppText(upgrade
                    ? PlanChangeNoticeScreen.upgradeText
                    : PlanChangeNoticeScreen.downgradeText,
                variant: AppTextVariant.h3, boxHeight: 160))),
          Positioned(left: 102, top: upgrade ? 490 : 491,
            child: SizedBox(width: 187, height: 56, child: AppButton(
              label: PlanChangeNoticeScreen.confirmLabel, fullWidth: true,
              onPressed: _confirm))),
          if (_popup) ..._resultPopup(),
        ]))),
    );
  }

  List<Widget> _resultPopup() => [
    Positioned.fill(child: IgnorePointer(child: Container(
      key: const Key('plan-notice-scrim'),
      color: FigmaTokens.colorBlack900.withValues(alpha: 0.25)))),
    Center(child: InfoPopup(
      key: const Key('plan-notice-popup'),
      title: widget.notice == PlanNotice.downgrade
          ? PlanChangeNoticeScreen.scheduledTitle
          : PlanChangeNoticeScreen.updatedTitle,
      text: '',
      width: widget.notice == PlanNotice.downgrade ? 226 : 228,
      height: widget.notice == PlanNotice.downgrade ? 128 : 96,
      textWidth: 178,
      onTap: widget.onDone,
    )),
  ];
}
