import 'package:material_ui/material_ui.dart';

import 'item_card.dart';
import 'models.dart';
import 'store.dart';

/// Home dashboard showing live item counts, shortcuts, and recent finds.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.onBrowse,
    required this.onReport,
    required this.onStaff,
    required this.onOpenItem,
  });

  final LostFoundStore store;
  final VoidCallback onBrowse;
  final VoidCallback onReport;
  final VoidCallback onStaff;
  final ValueChanged<FoundItem> onOpenItem;

  @override
  Widget build(BuildContext context) {
    final List<FoundItem> recent = store.items.take(3).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Campus Lost & Found Portal',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Browse items turned in across campus, submit a claim with proof, or log a new found item.',
                        style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: <Widget>[
                          FilledButton.icon(
                            onPressed: onBrowse,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                            ),
                            icon: const Icon(Icons.search, size: 18),
                            label: const Text('Browse Found Items'),
                          ),
                          OutlinedButton.icon(
                            onPressed: onReport,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Color(0xFF475569)),
                            ),
                            icon: const Icon(Icons.add_circle_outline, size: 18),
                            label: const Text('Log Found Item'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _StatBox(
                        label: 'Active Items',
                        count: store.activeItems.length,
                        color: const Color(0xFF0F766E),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatBox(
                        label: 'Pending Claims',
                        count: store.pendingClaims.length,
                        color: const Color(0xFFB45309),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatBox(
                        label: 'Claimed',
                        count: store.claimedItems.length,
                        color: const Color(0xFF2563EB),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: <Widget>[
                    const Text(
                      'Recently Found Items',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: onBrowse,
                      child: const Text('View all'),
                    ),
                  ],
                ),
                ...recent.map(
                  (FoundItem item) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      onTap: () => onOpenItem(item),
                      title: Text(
                        item.title,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${item.location} · ${formatDate(item.dateFound)}',
                      ),
                      trailing: StatusChip(status: item.status),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    onTap: onStaff,
                    leading: const Icon(
                      Icons.admin_panel_settings_outlined,
                      color: Color(0xFF2563EB),
                    ),
                    title: Text(
                      store.isStaff
                          ? 'Staff Panel Active'
                          : 'Staff Claim Review',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      store.isStaff
                          ? '${store.pendingClaims.length} pending claim(s) to review'
                          : 'Log in to verify student IDs and approve claims',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '$count',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
          ],
        ),
      ),
    );
  }
}
