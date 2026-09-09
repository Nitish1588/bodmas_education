import 'package:flutter/material.dart';

class NotificationFilterItem {
  final int id;
  final String name;

  const NotificationFilterItem({required this.id, required this.name});
}

class NotificationFilterSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<NotificationFilterItem> items;

  /// Only one item can be selected.
  final int? selectedId;

  final bool expanded;
  final ValueChanged<bool> onExpansionChanged;

  /// Returns selected item id.
  /// null means nothing is selected.
  final ValueChanged<int?> onSelectionChanged;

  final ScrollController scrollController;

  const NotificationFilterSection({
    super.key,
    required this.title,
    required this.icon,
    required this.items,
    required this.selectedId,
    required this.expanded,
    required this.onExpansionChanged,
    required this.onSelectionChanged,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: expanded,
            onExpansionChanged: onExpansionChanged,
            tilePadding: const EdgeInsets.symmetric(horizontal: 14),
            childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            leading: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF8F5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 19, color: const Color(0xFF2D8C7C)),
            ),
            title: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
              ),
            ),
            subtitle: Text(
              selectedId == null ? "All" : "1 selected",
              style: TextStyle(
                fontSize: 11,
                color: selectedId == null
                    ? const Color(0xFF94A3B8)
                    : const Color(0xFF2D8C7C),
                fontWeight: selectedId == null
                    ? FontWeight.w400
                    : FontWeight.w600,
              ),
            ),
            children: [_buildItems()],
          ),
        ),
      ),
    );
  }

  Widget _buildItems() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 220),
      child: Scrollbar(
        controller: scrollController,
        thumbVisibility: true,
        radius: const Radius.circular(10),
        child: ListView.builder(
          controller: scrollController,
          shrinkWrap: true,
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];

            final bool selected = selectedId == item.id;

            return InkWell(
              onTap: () {
                if (selected) {
                  // Tap again = clear selection.345
                  onSelectionChanged(null);
                } else {
                  // Select this item.
                  onSelectionChanged(item.id);
                }
              },
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
                child: Row(
                  children: [
                    Icon(
                      selected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 20,
                      color: selected
                          ? const Color(0xFF2D8C7C)
                          : const Color(0xFFCBD5E1),
                    ),

                    const SizedBox(width: 9),

                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: const Color(0xFF475569),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
