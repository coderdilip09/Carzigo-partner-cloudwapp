import 'dart:async';

import 'package:carzigo_partner/utils/app_strings.dart';
import 'package:carzigo_partner/utils/app_text_styles.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// iOS number pads have no Done key. Wrap number fields with
/// [AppNumberKeyboardDone] and place [AppIosNumberKeyboardHost] above
/// [Scaffold] (in [MaterialApp.builder]).
class AppIosNumberKeyboard {
  AppIosNumberKeyboard._();

  static final ValueNotifier<int> activeCount = ValueNotifier<int>(0);

  static bool get isIos => defaultTargetPlatform == TargetPlatform.iOS;

  static void attach() {
    if (!isIos) return;
    activeCount.value = activeCount.value + 1;
  }

  static void detach() {
    if (!isIos) return;
    final next = activeCount.value - 1;
    activeCount.value = next < 0 ? 0 : next;
  }
}

/// Host above Scaffold so [MediaQuery.viewInsets] are not cleared.
class AppIosNumberKeyboardHost extends StatelessWidget {
  const AppIosNumberKeyboardHost({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return ValueListenableBuilder<int>(
      valueListenable: AppIosNumberKeyboard.activeCount,
      builder: (context, activeCount, child) {
        final showDone =
            AppIosNumberKeyboard.isIos && activeCount > 0 && bottomInset > 0;

        return Stack(
          fit: StackFit.expand,
          children: [
            child!,
            if (showDone)
              Positioned(
                left: 0,
                right: 0,
                bottom: bottomInset,
                child: const AppIosNumberKeyboardDoneBar(),
              ),
          ],
        );
      },
      child: child,
    );
  }
}

/// Shows the iOS Done bar while any field inside [child] is focused.
class AppNumberKeyboardDone extends StatefulWidget {
  const AppNumberKeyboardDone({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;

  /// Set false when the field currently uses a non-numeric keyboard.
  final bool enabled;

  @override
  State<AppNumberKeyboardDone> createState() => _AppNumberKeyboardDoneState();
}

class _AppNumberKeyboardDoneState extends State<AppNumberKeyboardDone> {
  bool _hasFocus = false;
  bool _attached = false;

  void _sync() {
    final shouldAttach = mounted && widget.enabled && _hasFocus;
    if (shouldAttach == _attached) return;
    _attached = shouldAttach;
    if (shouldAttach) {
      AppIosNumberKeyboard.attach();
    } else {
      AppIosNumberKeyboard.detach();
    }
  }

  @override
  void didUpdateWidget(AppNumberKeyboardDone oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Deferred: the host must not be marked dirty during build.
    if (oldWidget.enabled != widget.enabled) scheduleMicrotask(_sync);
  }

  @override
  void dispose() {
    // Deferred: the host must not be marked dirty while the tree is locked.
    if (_attached) {
      _attached = false;
      scheduleMicrotask(AppIosNumberKeyboard.detach);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (hasFocus) {
        _hasFocus = hasFocus;
        _sync();
      },
      child: widget.child,
    );
  }
}

/// Native-style grey accessory bar with Done.
class AppIosNumberKeyboardDoneBar extends StatelessWidget {
  const AppIosNumberKeyboardDoneBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 0,
      color: const Color(0xFFD1D3D9),
      child: SizedBox(
        height: 44,
        width: double.infinity,
        child: Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: Text(
              AppStrings.done.tr(),
              style: AppTextStyles.style(
                color: const Color(0xFF007AFF),
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
