import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

/// `Login` ekranındaki shadcn floating-input bileşeninin Flutter eşi.
class FloatingInput extends StatefulWidget {
  const FloatingInput({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.obscureText = false,
    this.keyboardType,
    this.suffix,
    this.autofillHints,
    this.autofocus = false,
    this.inputFormatters,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffix;
  final List<String>? autofillHints;
  final bool autofocus;
  final List<TextInputFormatter>? inputFormatters;

  @override
  State<FloatingInput> createState() => _FloatingInputState();
}

class _FloatingInputState extends State<FloatingInput> {
  late final FocusNode _focus = FocusNode();
  late final TextEditingController _controller = TextEditingController(
    text: widget.value,
  );

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(covariant FloatingInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && widget.value != _controller.text) {
      _controller.text = widget.value;
      _controller.selection = TextSelection.collapsed(
        offset: widget.value.length,
      );
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final focused = _focus.hasFocus;
    final filled = _controller.text.isNotEmpty;
    final raised = focused || filled;

    return SizedBox(
      height: 56,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: focused ? c.primary : c.border,
                width: 1,
              ),
              boxShadow: focused
                  ? [
                      BoxShadow(
                        color: c.accent.withValues(alpha: 0.10),
                        blurRadius: 0,
                        spreadRadius: 4,
                      ),
                    ]
                  : null,
            ),
            padding: EdgeInsets.only(
              left: 16,
              right: widget.suffix == null ? 16 : 48,
              top: raised ? 18 : 0,
            ),
            alignment: Alignment.centerLeft,
            child: TextField(
              focusNode: _focus,
              controller: _controller,
              autofocus: widget.autofocus,
              obscureText: widget.obscureText,
              keyboardType: widget.keyboardType,
              autofillHints: widget.autofillHints,
              inputFormatters: widget.inputFormatters,
              cursorColor: c.primary,
              style: TextStyle(fontSize: 16, color: c.foreground),
              decoration: const InputDecoration(
                isCollapsed: true,
                contentPadding: EdgeInsets.symmetric(vertical: 4),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
              onChanged: (v) {
                widget.onChanged(v);
                setState(() {});
              },
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 180),
            curve: const Cubic(0.4, 0, 0.2, 1),
            left: raised ? 12 : 16,
            top: raised ? -8 : 16,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: raised
                  ? const EdgeInsets.symmetric(horizontal: 6)
                  : EdgeInsets.zero,
              decoration: BoxDecoration(
                color: raised ? c.card : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
              ),
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 180),
                style: TextStyle(
                  color: raised ? c.primary : c.mutedForeground,
                  fontSize: raised ? 12 : 16,
                  fontWeight: FontWeight.w500,
                ),
                child: Text(widget.label),
              ),
            ),
          ),
          if (widget.suffix != null)
            Positioned(
              right: 12,
              top: 0,
              bottom: 0,
              child: Center(child: widget.suffix!),
            ),
        ],
      ),
    );
  }
}
