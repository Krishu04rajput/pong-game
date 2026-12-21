// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class HoldButton extends StatefulWidget {
  const HoldButton({
    super.key,
    required this.label,
    required this.onChanged,
    this.accent = const Color(0xFF55E6E0),
    this.compact = false,
  });
  final String label;
  final ValueChanged<bool> onChanged;
  final Color accent;
  final bool compact;

  @override
  State<HoldButton> createState() => _HoldButtonState();
}

class _HoldButtonState extends State<HoldButton> {
  final Set<int> _pointers = <int>{};

  void _down(PointerEvent event) {
    _pointers.add(event.pointer);
    widget.onChanged(true);
    setState(() {});
  }

  void _up(PointerEvent event) {
    _pointers.remove(event.pointer);
    widget.onChanged(_pointers.isNotEmpty);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final active = _pointers.isNotEmpty;
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _down,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 70),
        width: widget.compact ? 54 : 58,
        height: widget.compact ? 38 : 58,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active
              ? widget.accent.withValues(alpha: .28)
              : const Color(0xFF172330),
          borderRadius: BorderRadius.circular(widget.compact ? 12 : 30),
          border: Border.all(
            color: widget.accent.withValues(alpha: active ? 1 : .55),
            width: 1.4,
          ),
          boxShadow: active
              ? [BoxShadow(color: widget.accent.withValues(alpha: .2), blurRadius: 14)]
              : const [],
        ),
        child: Text(
          widget.label,
          style: TextStyle(
            color: active ? Colors.white : widget.accent,
            fontWeight: FontWeight.w800,
            fontSize: widget.compact ? 10 : 18,
          ),
        ),
      ),
    );
  }
}
