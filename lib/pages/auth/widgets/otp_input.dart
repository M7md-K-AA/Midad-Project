import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/resources/app_sizes.dart';

/// Aged-paper OTP digit boxes with auto-advance and backspace navigation.
class OtpInput extends StatefulWidget {
  final int length;
  final ValueChanged<String> onChanged;
  final bool hasError;

  const OtpInput({
    super.key,
    required this.length,
    required this.onChanged,
    this.hasError = false,
  });

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(widget.length, (index) {
      final node = FocusNode();
      node.addListener(() {
        if (mounted) setState(() {});
      });
      return node;
    });
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  String get _code => _controllers.map((c) => c.text).join();

  void _handleChanged(int index, String value) {
    if (value.isNotEmpty) {
      if (index < widget.length - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    }
    widget.onChanged(_code);
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace) {
      final focusedIndex = _focusNodes.indexWhere((n) => n.hasFocus);
      if (focusedIndex > 0 && _controllers[focusedIndex].text.isEmpty) {
        _controllers[focusedIndex - 1].clear();
        _focusNodes[focusedIndex - 1].requestFocus();
        widget.onChanged(_code);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _handleKey,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            for (var i = 0; i < widget.length; i++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: i == widget.length - 1 ? 0 : AppSizes.spacingXS,
                  ),
                  child: _OtpBox(
                    controller: _controllers[i],
                    focusNode: _focusNodes[i],
                    hasError: widget.hasError,
                    onChanged: (value) => _handleChanged(i, value),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OtpBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasError;
  final ValueChanged<String> onChanged;

  const _OtpBox({
    required this.controller,
    required this.focusNode,
    required this.hasError,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isFocused = focusNode.hasFocus;
    final borderColor = hasError
        ? colors.error
        : isFocused
            ? colors.primary
            : context.isDark
                ? colors.outlineVariant
                : colors.secondary.withValues(alpha: 0.45);

    return Container(
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.isDark
            ? colors.surfaceContainerHigh
            : colors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
        border: Border.all(color: borderColor, width: isFocused ? 1.5 : 1),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: context.textTheme.headlineSmall?.copyWith(
          color: colors.onSurface,
          fontWeight: FontWeight.w700,
        ),
        cursorColor: colors.primary,
        decoration: const InputDecoration(
          counterText: '',
          filled: false,
          isDense: true,
          contentPadding: EdgeInsets.zero,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
        ),
        onChanged: onChanged,
      ),
    );
  }
}
