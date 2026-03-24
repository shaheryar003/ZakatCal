import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AmountInputField extends StatefulWidget {
  final String label;
  final String currencySymbol;
  final double initialValue;
  final ValueChanged<double> onChanged;
  final String? hint;
  final bool enabled;

  const AmountInputField({
    super.key,
    required this.label,
    required this.currencySymbol,
    required this.initialValue,
    required this.onChanged,
    this.hint,
    this.enabled = true,
  });

  @override
  State<AmountInputField> createState() => _AmountInputFieldState();
}

class _AmountInputFieldState extends State<AmountInputField> {
  late TextEditingController _controller;
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialValue == 0
          ? ''
          : widget.initialValue.toStringAsFixed(
              widget.initialValue == widget.initialValue.roundToDouble()
                  ? 0
                  : 2,
            ),
    );
  }

  @override
  void didUpdateWidget(AmountInputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_hasFocus && oldWidget.initialValue != widget.initialValue) {
      _controller.text = widget.initialValue == 0
          ? ''
          : widget.initialValue.toStringAsFixed(
              widget.initialValue == widget.initialValue.roundToDouble()
                  ? 0
                  : 2,
            );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color mosGreen = Color(0xFF2C3E2D);

    return Focus(
      onFocusChange: (hasFocus) {
        setState(() => _hasFocus = hasFocus);
      },
      child: TextFormField(
        controller: _controller,
        enabled: widget.enabled,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
        ],
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint ?? '0.00',
          prefixText: '${widget.currencySymbol} ',
          prefixStyle: TextStyle(
            color: mosGreen,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
          labelStyle: TextStyle(
            color: Colors.grey[600],
            fontSize: 13,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: mosGreen, width: 2),
          ),
          filled: true,
          fillColor: widget.enabled ? Colors.grey[50] : Colors.grey[100],
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          isDense: true,
        ),
        onChanged: (text) {
          final value = double.tryParse(text) ?? 0.0;
          widget.onChanged(value);
        },
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
