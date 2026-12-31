import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ui/theme.dart';

/// The app draws under the transparent title bar, so it leaves room for the
/// standard window buttons and moves the window itself.
abstract final class MacWindow {
  static const _channel = MethodChannel('orbit/window');

  /// Height of the toolbar row, which centers the window buttons.
  static const double toolbarHeight = 52;

  /// Space the window buttons need on the left.
  static const double buttonsWidth = 88;

  /// Room above screens that have no toolbar, such as onboarding.
  static const double titleBarHeight = 36;

  /// Full screen hides the title bar and its buttons.
  static final ValueNotifier<bool> fullScreen = ValueNotifier(false);

  static var _listening = false;

  static void listen() {
    if (_listening) return;
    _listening = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'fullScreen') {
        fullScreen.value = call.arguments == true;
      }
    });
  }

  static void startDrag() => _send('startDrag');

  /// Zooms or minimizes, whichever the user chose in System Settings.
  static void titleBarDoubleClick() => _send('titleBarDoubleClick');

  /// Empties the clipboard, as copying files does, without putting anything
  /// from the vault on it. Returns a mark for [clipboardMark].
  static Future<int?> takeClipboard() => _ask('takeClipboard');

  /// Changes whenever any app copies something.
  static Future<int?> clipboardMark() => _ask('clipboardMark');

  static Future<int?> _ask(String method) async {
    try {
      return await _channel.invokeMethod<int>(method);
    } on MissingPluginException {
      return null;
    }
  }

  static void _send(String method) {
    unawaited(
      _channel.invokeMethod<void>(method).catchError(
            (Object _) {},
            test: (error) => error is MissingPluginException,
          ),
    );
  }
}

/// Wraps every screen: reserves the title bar as top padding and lets the user
/// drag the window by it. Does nothing on Android.
class MacWindowFrame extends StatefulWidget {
  const MacWindowFrame({super.key, required this.child});

  final Widget child;

  @override
  State<MacWindowFrame> createState() => _MacWindowFrameState();
}

class _MacWindowFrameState extends State<MacWindowFrame> {
  @override
  void initState() {
    super.initState();
    if (orbitIsDesktop) MacWindow.listen();
  }

  @override
  Widget build(BuildContext context) {
    if (!orbitIsDesktop) return widget.child;
    return ValueListenableBuilder<bool>(
      valueListenable: MacWindow.fullScreen,
      child: widget.child,
      builder: (context, fullScreen, child) {
        final media = MediaQuery.of(context);
        final top = fullScreen ? 0.0 : MacWindow.titleBarHeight;
        return Stack(
          children: [
            MediaQuery(
              data: media.copyWith(
                padding: media.padding.copyWith(top: top),
                viewPadding: media.viewPadding.copyWith(top: top),
              ),
              child: child!,
            ),
            if (!fullScreen)
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: MacWindow.toolbarHeight,
                child: RawGestureDetector(
                  behavior: HitTestBehavior.translucent,
                  excludeFromSemantics: true,
                  gestures: {
                    _WindowDragRecognizer: GestureRecognizerFactoryWithHandlers<
                        _WindowDragRecognizer>(
                      _WindowDragRecognizer.new,
                      (_) {},
                    ),
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Starts a window drag after a clear movement, so clicks on buttons and text
/// selection in the search field underneath still win.
class _WindowDragRecognizer extends OneSequenceGestureRecognizer {
  static const _slop = 6.0;
  Offset _start = Offset.zero;
  var _moved = false;
  var _accepted = false;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    if (event.buttons != kPrimaryButton) return;
    _start = event.position;
    _moved = false;
    _accepted = false;
    super.addAllowedPointer(event);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerMoveEvent) {
      if (_moved || (event.position - _start).distance <= _slop) return;
      _moved = true;
      if (_accepted) {
        MacWindow.startDrag();
      } else {
        resolve(GestureDisposition.accepted);
      }
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      if (!_accepted) resolve(GestureDisposition.rejected);
      stopTrackingPointer(event.pointer);
    }
  }

  @override
  void acceptGesture(int pointer) {
    // With nothing else under the pointer this wins before any movement.
    _accepted = true;
    if (_moved) MacWindow.startDrag();
  }

  @override
  void didStopTrackingLastPointer(int pointer) {}

  @override
  String get debugDescription => 'window drag';
}
