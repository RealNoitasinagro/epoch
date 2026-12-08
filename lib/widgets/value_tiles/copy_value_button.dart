import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../app/layout_constants.dart';

class CopyValueButton extends StatefulWidget {
  final String tooltip;
  final Color? color;
  final void Function({required bool withLabel}) onCopy;

  const CopyValueButton({
    super.key,
    required this.tooltip,
    required this.onCopy,
    this.color,
  });

  @override
  State<CopyValueButton> createState() => _CopyValueButtonState();
}

class _CopyValueButtonState extends State<CopyValueButton> {
  static const _valueOnlyDelay = Duration(milliseconds: 1500);

  Timer? _tooltipTimer;
  Timer? _valueOnlyTimer;
  bool _tooltipWasShown = false;

  void _cancelTimers() {
    _tooltipTimer?.cancel();
    _tooltipTimer = null;

    _valueOnlyTimer?.cancel();
    _valueOnlyTimer = null;
  }

  void _onPointerDown(PointerDownEvent event) {
    _cancelTimers();
    _tooltipWasShown = false;

    _tooltipTimer = Timer(kLongPressTimeout, () {
      _tooltipWasShown = true;
    });

    _valueOnlyTimer = Timer(_valueOnlyDelay, () {
      widget.onCopy(withLabel: false);
    });
  }

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      triggerMode: TooltipTriggerMode.longPress,
      showDuration: const Duration(milliseconds: 1500),
      child: Listener(
        onPointerDown: _onPointerDown,
        onPointerUp: (_) => _cancelTimers(),
        onPointerCancel: (_) => _cancelTimers(),
        child: IconButton(
          icon: const Icon(Icons.copy, size: kIconSizeDefault),
          color: widget.color,
          onPressed: () {
            if (_tooltipWasShown) return;
            widget.onCopy(withLabel: true);
          },
        ),
      ),
    );
  }
}
