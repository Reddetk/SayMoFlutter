import 'package:flutter/widgets.dart';

enum AppControlPhase { idle, hovered, pressed, disabled, loading }

/// Project policy, not a new Figma variant collection.
class AppControlState {
  const AppControlState._(this.phase, this.focused);
  final AppControlPhase phase;
  final bool focused;
  bool get blocked => phase == AppControlPhase.disabled || phase == AppControlPhase.loading;
  bool get highlighted => phase == AppControlPhase.hovered || phase == AppControlPhase.pressed;

  static AppControlState resolve(Set<WidgetState> states, {bool isLoading = false}) {
    // Loading is explicit: TextButton also reports disabled while busy.
    final AppControlPhase phase;
    if (isLoading) {
      phase = AppControlPhase.loading;
    } else if (states.contains(WidgetState.disabled)) {
      phase = AppControlPhase.disabled;
    } else if (states.contains(WidgetState.pressed)) {
      phase = AppControlPhase.pressed;
    } else if (states.contains(WidgetState.hovered)) {
      phase = AppControlPhase.hovered;
    } else {
      phase = AppControlPhase.idle;
    }
    final blocked = phase == AppControlPhase.disabled || phase == AppControlPhase.loading;
    return AppControlState._(phase, !blocked && states.contains(WidgetState.focused));
  }
}
