import 'package:flutter/material.dart';

class AppDropdown extends StatefulWidget {
  final String title;
  final IconData icon;
  final String selectedText;
  final bool selected;
  final bool expanded;
  final VoidCallback onTap;
  final Widget child;

  const AppDropdown({
    super.key,
    required this.title,
    required this.icon,
    required this.selectedText,
    required this.selected,
    required this.expanded,
    required this.onTap,
    required this.child,
  });

  static const Color primary = Color(0xFF0B6E5D);
  static const Color primaryLight = Color(0xFFEAF5F2);
  static const Color textDark = Color(0xFF29332E);
  static const Color textMedium = Color(0xFF68736D);
  static const Color textLight = Color(0xFF98A19C);
  static const Color border = Color(0xFFE2E9E5);

  @override
  State<AppDropdown> createState() => _AppDropdownState();
}

class _AppDropdownState extends State<AppDropdown> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: widget.selected
              ? AppDropdown.primary.withValues(alpha: 0.30)
              : AppDropdown.border,
        ),
        boxShadow: widget.expanded
            ? [
                BoxShadow(
                  color: AppDropdown.primary.withValues(alpha: 0.035),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          // Dropdown header
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(13),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: widget.selected
                            ? AppDropdown.primaryLight
                            : const Color(0xFFF4F6F5),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(
                        widget.icon,
                        size: 17,
                        color: widget.selected
                            ? AppDropdown.primary
                            : const Color(0xFF7C8580),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppDropdown.textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.selected
                                ? widget.selectedText
                                : 'Select ${widget.title}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: widget.selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: widget.selected
                                  ? AppDropdown.primary
                                  : AppDropdown.textLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: widget.expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 180),
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 21,
                        color: Color(0xFF7B847E),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Dropdown options
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: ScrollbarTheme(
                  data: ScrollbarThemeData(
                    thumbColor: WidgetStateProperty.all(
                      AppDropdown.primary.withValues(alpha: 0.55),
                    ),
                    trackColor: WidgetStateProperty.all(
                      AppDropdown.primary.withValues(alpha: 0.06),
                    ),
                    trackBorderColor: WidgetStateProperty.all(
                      Colors.transparent,
                    ),
                    thickness: WidgetStateProperty.all(4),
                    radius: const Radius.circular(20),
                    minThumbLength: 35,
                    crossAxisMargin: 2,
                    mainAxisMargin: 3,
                  ),
                  child: Scrollbar(
                    controller: _scrollController,
                    thumbVisibility: true,
                    trackVisibility: false,
                    interactive: true,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 220),
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(right: 7),
                        child: widget.child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            crossFadeState: widget.expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 180),
          ),
        ],
      ),
    );
  }
}

class DropdownOptions extends StatelessWidget {
  final List<String> items;
  final String selectedValue;
  final ValueChanged<String> onSelected;

  const DropdownOptions({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: items.length,
      separatorBuilder: (_, __) => const Divider(
        height: 1,
        indent: 40,
        endIndent: 8,
        color: Color(0xFFEDF1EE),
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        final isSelected = selectedValue == item;

        return Material(
          color: Colors.white,
          child: ListTile(
            dense: true,
            visualDensity: const VisualDensity(vertical: -3),
            contentPadding: const EdgeInsets.symmetric(horizontal: 9),
            leading: Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              size: 19,
              color: isSelected ? AppDropdown.primary : const Color(0xFFC9D1CC),
            ),
            title: Text(
              item,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected
                    ? AppDropdown.primary
                    : const Color(0xFF58615B),
              ),
            ),
            onTap: () => onSelected(item),
          ),
        );
      },
    );
  }
}
