import 'package:flutter/material.dart';

/// 🔹 Input Field Widget (method)
Widget inputField(
    String label,
    IconData icon, {
      int maxLines = 1,
      TextInputType keyboardType = TextInputType.text,
      TextEditingController? controller,
    }) {
  return TextField(
    controller: controller,
    maxLines: maxLines,
    keyboardType: keyboardType,
    style: TextStyle(color: Color(0xFF333333)),

    decoration: InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Color(0xFF333333)),
      prefixIcon: Icon(
        icon,
        color: const Color(0xFF2D8C7C),
      ),

      filled: true,
      fillColor: const Color(0xFFF6FAF9),

      contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Color(0xFF333333), width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Color(0xFF2D8C7C), width: 2),
      ),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
}

/// 🔹 Dropdown Widget (method)
Widget dropdownField({
  required String label,
  required String? value,
  required List<String> items,
  List<String>? values,
  required Function(String?) onChanged,
}) {
  return DropdownButtonFormField<String>(
    isExpanded: true,
    initialValue: value,
    iconEnabledColor: const Color(0xFF2D8C7C),
    menuMaxHeight: 250,
    dropdownColor: Colors.white,
    elevation: 3,
    borderRadius: BorderRadius.circular(10),

    items: List.generate(items.length, (index) {
      return DropdownMenuItem<String>(
        value: values != null ? values[index] : items[index],
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.centerLeft,
          child: Text(
            items[index],
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w400,
              color: Color(0xFF333333),
            ),
          ),
        ),
      );
    }).toList(),

    onChanged: items.isEmpty ? null : onChanged,

    decoration: InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFF333333)),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        vertical: 15,
        horizontal: 15,
      ),
      filled: true,
      fillColor: const Color(0xFFF6FAF9),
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
          color: Color(0xFF2D8C7C),
          width: 2,
        ),
      ),
    ),
  );

}
