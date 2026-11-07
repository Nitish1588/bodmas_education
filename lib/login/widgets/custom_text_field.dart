import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData? icon; // optional icon
  final TextInputType keyboardType;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.icon, // optional
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Color(0xFF333333)),
        floatingLabelStyle: const TextStyle(
          color: Color(0xFF0B3E11),
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        hintText: hint,

        // icon optional
        prefixIcon: icon != null ? Icon(icon, color: Color(0xFF333333)) : null,

        filled: true,
        fillColor: Colors.grey.shade100,

        contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Color(0xFF333333), width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Color(0xFF0B3E11), width: 2),
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

}



class CustomDropdown extends StatelessWidget {
  final int? value;
  final String label;
  final String hint;
  final IconData? icon;

  final List<DropdownMenuItem<int>> items;
  final ValueChanged<int?>? onChanged;

  final bool isLoading;
  final String loadingText;
  final bool enabled;

  const CustomDropdown({
    super.key,
    required this.value,
    required this.label,
    required this.hint,
    required this.items,
    required this.onChanged,
    this.icon,
    this.isLoading = false,
    this.loadingText = 'Loading...',
    this.enabled = true,
  });

  static const Color primaryColor = Color(0xFF0B3E11);
  static const Color textColor = Color(0xFF333333);
  static const Color hintColor = Color(0xFF888888);

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = enabled && !isLoading;

    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,

        labelStyle: const TextStyle(
          color: textColor,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),

        floatingLabelStyle: const TextStyle(
          color: primaryColor,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),

        filled: true,
        fillColor: isEnabled
            ? const Color(0xFFF7F7F7)
            : const Color(0xFFEDEDED),

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 4,
        ),

        enabled: isEnabled,

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: Color(0xFF333333),
            width: 2,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(

            color: primaryColor,
            width: 2,
          ),
        ),

        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: Colors.grey.shade400,
            width: 2,
          ),
        ),
      ),

      child: isLoading
          ? _buildLoading()
          : _buildDropdown(isEnabled),
    );
  }

  Widget _buildLoading() {
    return SizedBox(
      height: 42,
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              color: textColor,
              size: 21,
            ),
            const SizedBox(width: 10),
          ],

          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: primaryColor,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              loadingText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: hintColor,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(bool isEnabled) {
    return Row(
      children: [
        // FIELD ICON - sirf ek baar
        if (icon != null) ...[
          Icon(
            icon,
            color: textColor,
            size: 21,
          ),
          const SizedBox(width: 10),
        ],

        Expanded(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: _getValidValue(),

              isExpanded: true,
              isDense: true,

              dropdownColor: Colors.white,
              borderRadius: BorderRadius.circular(12),
              elevation: 4,
              menuMaxHeight: 300,

              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: textColor,
                size: 26,
              ),

              hint: Text(
                hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: hintColor,
                  fontSize: 14,
                ),
              ),

              // IMPORTANT:
              // Selected item ke andar jo Row/Icon hai
              // usko direct field mein render nahi karna.
              selectedItemBuilder: (context) {
                return items.map((item) {
                  return _getSelectedText(item);
                }).toList();
              },

              items: items,

              onChanged: isEnabled ? onChanged : null,
            ),
          ),
        ),
      ],
    );
  }


  Widget _getSelectedText(DropdownMenuItem<int> item) {
    Widget child = item.child;

    // Agar item ke andar Row hai to uska text directly
    // selected field mein nahi nikal sakte reliably.
    //
    // Isliye selectedItemBuilder mein item.child ko
    // same layout mein rakha ja raha hai, lekin field ka
    // outer icon already separate hai.
    return Align(
      alignment: Alignment.centerLeft,
      child: child,
    );
  }

  int? _getValidValue() {
    if (value == null) {
      return null;
    }

    final bool exists = items.any(
          (item) => item.value == value,
    );

    return exists ? value : null;
  }
}