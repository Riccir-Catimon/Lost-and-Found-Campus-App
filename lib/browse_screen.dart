import 'package:material_ui/material_ui.dart';

import 'detail_screen.dart';
import 'item_card.dart';
import 'models.dart';
import 'store.dart';

/// Searchable and filterable Found Items list matching `campus-lost-found-portal`.
class BrowseScreen extends StatefulWidget {
  const BrowseScreen({
    super.key,
    required this.store,
    required this.onOpenItem,
  });

  final LostFoundStore store;
  final ValueChanged<FoundItem> onOpenItem;

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _category = 'All Categories';
  String _dateRange = 'All Dates';
  String _location = 'All Locations';
  bool _showClaimed = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _category = 'All Categories';
      _dateRange = 'All Dates';
      _location = 'All Locations';
      _showClaimed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<String> locations = widget.store.locations;
    if (!locations.contains(_location)) _location = 'All Locations';

    final List<FoundItem> visible = widget.store.items
        .where(
          (FoundItem item) => item.matches(
            query: _query,
            categoryFilter: _category,
            locationFilter: _location,
            dateFilter: _dateRange,
            showClaimed: _showClaimed,
          ),
        )
        .toList();

    final bool filtered = _query.isNotEmpty ||
        _category != 'All Categories' ||
        _dateRange != 'All Dates' ||
        _location != 'All Locations' ||
        _showClaimed;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          'Search Currently Found Items',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _searchController,
                          onChanged: (String v) => setState(() => _query = v),
                          decoration: const InputDecoration(
                            hintText: "Search items (e.g. 'backpack', 'keys')...",
                            prefixIcon: Icon(Icons.search, size: 19),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            _dropdown(
                              value: _category,
                              options: <String>[
                                'All Categories',
                                ...itemCategories,
                              ],
                              onChanged: (String v) =>
                                  setState(() => _category = v),
                            ),
                            _dropdown(
                              value: _dateRange,
                              options: dateRanges,
                              onChanged: (String v) =>
                                  setState(() => _dateRange = v),
                            ),
                            _dropdown(
                              value: _location,
                              options: locations,
                              onChanged: (String v) =>
                                  setState(() => _location = v),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            FilterChip(
                              label: const Text('Show Claimed'),
                              selected: _showClaimed,
                              onSelected: (bool v) =>
                                  setState(() => _showClaimed = v),
                            ),
                            const Spacer(),
                            if (filtered)
                              TextButton(
                                onPressed: _clearFilters,
                                child: const Text('Clear Filters'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'CURRENTLY LOGGED: ${visible.length} ACTIVE ITEMS',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 10),
                if (visible.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Center(
                        child: Column(
                          children: <Widget>[
                            const Text('No found items match your filters.'),
                            if (filtered) ...<Widget>[
                              const SizedBox(height: 8),
                              OutlinedButton(
                                onPressed: _clearFilters,
                                child: const Text('Reset Filters'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints box) {
                      final int cols =
                          box.maxWidth >= 860 ? 3 : box.maxWidth >= 560 ? 2 : 1;
                      final double width =
                          (box.maxWidth - (12.0 * (cols - 1))) / cols;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: visible.map((FoundItem item) {
                          return SizedBox(
                            width: width,
                            child: ItemCard(
                              item: item,
                              onTap: () => widget.onOpenItem(item),
                              onClaim: () => showClaimDialog(
                                context: context,
                                item: item,
                                store: widget.store,
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _dropdown({
    required String value,
    required List<String> options,
    required ValueChanged<String> onChanged,
  }) {
    return SizedBox(
      width: 190,
      child: DropdownButtonFormField<String>(
        initialValue: value,
        isExpanded: true,
        items: options
            .map(
              (String opt) => DropdownMenuItem<String>(
                value: opt,
                child: Text(opt, overflow: TextOverflow.ellipsis),
              ),
            )
            .toList(),
        onChanged: (String? next) {
          if (next != null) onChanged(next);
        },
      ),
    );
  }
}
