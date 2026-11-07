import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const Color loanForest = Color(0xFF103D32);
const Color loanGreen = Color(0xFF0B6E5D);
const Color loanGreenLight = Color(0xFFEAF6F0);
const Color loanGold = Color(0xFFF2C14E);
const Color loanInk = Color(0xFF1B3029);
const Color loanMuted = Color(0xFF718078);
const Color loanCanvas = Color(0xFFF6F9F7);
const Color loanBorder = Color(0xFFE1EAE4);

String money(num value) =>
    NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0).format(value);

String compactMoney(num value) =>
    NumberFormat.compactCurrency(locale: 'en_IN', symbol: '₹', decimalDigits: 1)
        .format(value);

class LoanSectionTitle extends StatelessWidget {
  const LoanSectionTitle({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12, top: 8),
        child: Row(
          children: [
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: loanGreenLight,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: loanGreen),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                        color: loanInk,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      )),
                  const SizedBox(height: 3),
                  Text(subtitle,
                      style: const TextStyle(color: loanMuted, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      );
}

class LoanCard extends StatelessWidget {
  const LoanCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: loanBorder),
          boxShadow: const [
            BoxShadow(
              color: Color(0x080B3D32),
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: child,
      );
}

class LoanTextField extends StatelessWidget {
  const LoanTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.keyboardType,
    this.prefix,
    this.validator,
    this.readOnly = false,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final TextInputType? keyboardType;
  final String? prefix;
  final String? Function(String?)? validator;
  final bool readOnly;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        keyboardType: keyboardType ?? TextInputType.text,
        readOnly: readOnly,
        validator: validator,
        style: const TextStyle(
          color: loanInk,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixText: prefix,
          labelStyle: const TextStyle(color: loanMuted, fontSize: 13),
          filled: true,
          fillColor: const Color(0xFFFAFCFA),
          contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: loanBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: loanBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: loanGreen, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: Colors.redAccent),
          ),
        ),
      );
}

class GlobalSlider extends StatelessWidget {
  const GlobalSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.valueLabel,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String valueLabel;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label,
                    style: const TextStyle(
                        color: loanInk, fontWeight: FontWeight.w600, fontSize: 13)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: loanGreenLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(valueLabel,
                    style: const TextStyle(
                        color: loanGreen, fontWeight: FontWeight.w800, fontSize: 12)),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: loanGreen,
              inactiveTrackColor: const Color(0xFFDDE9E1),
              thumbColor: loanGold,
              overlayColor: loanGreen.withValues(alpha: .10),
              trackHeight: 4,
            ),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
        ],
      );



}


