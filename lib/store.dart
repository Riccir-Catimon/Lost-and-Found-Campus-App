import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'models.dart';

/// Handles all Hive storage, demo seeding, claim workflows, and staff login.
class LostFoundStore extends ChangeNotifier {
  LostFoundStore._(this._itemsBox, this._claimsBox, this._metaBox);

  static const String demoStaffEmail = 'staff@campus.edu';
  static const String demoStaffPin = 'campus2024';

  final Box<dynamic> _itemsBox;
  final Box<dynamic> _claimsBox;
  final Box<dynamic> _metaBox;

  bool isStaff = false;

  static Future<LostFoundStore> open() async {
    await Hive.initFlutter();
    return _openBoxes();
  }

  // Separate opener for automated tests using a temporary folder.
  static Future<LostFoundStore> openForTest(String path) async {
    Hive.init(path);
    return _openBoxes();
  }

  static Future<LostFoundStore> _openBoxes() async {
    final Box<dynamic> items = await Hive.openBox<dynamic>('found_items');
    final Box<dynamic> claims = await Hive.openBox<dynamic>('claims');
    final Box<dynamic> meta = await Hive.openBox<dynamic>('app_meta');
    final LostFoundStore store = LostFoundStore._(items, claims, meta);
    await store._seedIfFirstRun();
    return store;
  }

  List<FoundItem> get items {
    final List<FoundItem> list = _itemsBox.values
        .map((dynamic e) => FoundItem.fromMap(e as Map<dynamic, dynamic>))
        .toList();
    list.sort((FoundItem a, FoundItem b) => b.dateFound.compareTo(a.dateFound));
    return list;
  }

  List<FoundItem> get activeItems =>
      items.where((FoundItem i) => i.status != ItemStatus.claimed).toList();

  List<FoundItem> get claimedItems =>
      items.where((FoundItem i) => i.status == ItemStatus.claimed).toList();

  List<ClaimRequest> get claims {
    final List<ClaimRequest> list = _claimsBox.values
        .map((dynamic e) => ClaimRequest.fromMap(e as Map<dynamic, dynamic>))
        .toList();
    list.sort((ClaimRequest a, ClaimRequest b) =>
        b.submittedAt.compareTo(a.submittedAt));
    return list;
  }

  List<ClaimRequest> get pendingClaims =>
      claims.where((ClaimRequest c) => c.status == ClaimStatus.pending).toList();

  List<String> get locations {
    final List<String> unique = <String>{
      for (final FoundItem item in items) item.location,
    }.toList()
      ..sort();
    return <String>['All Locations', ...unique];
  }

  FoundItem? findItem(String id) {
    final dynamic raw = _itemsBox.get(id);
    return raw == null ? null : FoundItem.fromMap(raw as Map<dynamic, dynamic>);
  }

  List<ClaimRequest> claimsForItem(String itemId) =>
      claims.where((ClaimRequest c) => c.itemId == itemId).toList();

  Future<void> saveItem(FoundItem item) async {
    await _itemsBox.put(item.id, item.toMap());
    notifyListeners();
  }

  Future<void> deleteItem(String itemId) async {
    await _itemsBox.delete(itemId);
    for (final ClaimRequest c in claimsForItem(itemId)) {
      await _claimsBox.delete(c.id);
    }
    notifyListeners();
  }

  Future<void> submitClaim(ClaimRequest claim) async {
    await _claimsBox.put(claim.id, claim.toMap());
    final FoundItem? item = findItem(claim.itemId);
    if (item != null) {
      await _itemsBox.put(
        item.id,
        item.copyWith(status: ItemStatus.pendingClaim).toMap(),
      );
    }
    notifyListeners();
  }

  Future<void> approveClaim(String claimId) async {
    final dynamic raw = _claimsBox.get(claimId);
    if (raw == null) return;
    final ClaimRequest claim = ClaimRequest.fromMap(raw as Map<dynamic, dynamic>);
    await _claimsBox.put(
      claim.id,
      claim.copyWith(status: ClaimStatus.approved).toMap(),
    );

    // Reject any competing pending claims on the same item.
    for (final ClaimRequest other in claimsForItem(claim.itemId)) {
      if (other.id != claim.id && other.status == ClaimStatus.pending) {
        await _claimsBox.put(
          other.id,
          other.copyWith(status: ClaimStatus.rejected).toMap(),
        );
      }
    }

    final FoundItem? item = findItem(claim.itemId);
    if (item != null) {
      await _itemsBox.put(
        item.id,
        item.copyWith(status: ItemStatus.claimed).toMap(),
      );
    }
    notifyListeners();
  }

  Future<void> rejectClaim(String claimId) async {
    final dynamic raw = _claimsBox.get(claimId);
    if (raw == null) return;
    final ClaimRequest claim = ClaimRequest.fromMap(raw as Map<dynamic, dynamic>);
    await _claimsBox.put(
      claim.id,
      claim.copyWith(status: ClaimStatus.rejected).toMap(),
    );

    final bool hasOtherPending = claimsForItem(claim.itemId).any(
      (ClaimRequest c) => c.id != claim.id && c.status == ClaimStatus.pending,
    );
    final FoundItem? item = findItem(claim.itemId);
    if (item != null && !hasOtherPending && item.status != ItemStatus.claimed) {
      await _itemsBox.put(
        item.id,
        item.copyWith(status: ItemStatus.unclaimed).toMap(),
      );
    }
    notifyListeners();
  }

  bool loginStaff(String email, String pin) {
    final bool ok =
        email.trim().toLowerCase() == demoStaffEmail && pin == demoStaffPin;
    if (ok) {
      isStaff = true;
      notifyListeners();
    }
    return ok;
  }

  void logoutStaff() {
    isStaff = false;
    notifyListeners();
  }

  Future<void> resetDemoData() async {
    await _itemsBox.clear();
    await _claimsBox.clear();
    await _metaBox.put('seeded', false);
    await _seedIfFirstRun();
    notifyListeners();
  }

  // Seed the 6 sample items from the Figma wireframe on first launch.
  Future<void> _seedIfFirstRun() async {
    if (_metaBox.get('seeded') == true) return;

    final DateTime now = DateTime.now();
    final List<FoundItem> starter = <FoundItem>[
      FoundItem(
        id: 'item-1',
        title: 'Black Backpack',
        category: 'Bags',
        location: 'Library 2nd Floor',
        dateFound: now.subtract(const Duration(days: 1)),
        description:
            'Black canvas backpack found near the quiet study tables.',
        status: ItemStatus.unclaimed,
      ),
      FoundItem(
        id: 'item-2',
        title: 'iPhone 15 Pro',
        category: 'Electronics',
        location: 'Campus Center Food Court',
        dateFound: now.subtract(const Duration(days: 2)),
        description:
            'Titanium iPhone 15 Pro in a clear case left on a dining table.',
        status: ItemStatus.unclaimed,
      ),
      FoundItem(
        id: 'item-3',
        title: 'Silver Keys with Blue Carabiner',
        category: 'Keys',
        location: 'Recreation Gym Lobby',
        dateFound: now.subtract(const Duration(days: 4)),
        description:
            'Three silver keys attached to a blue climbing carabiner.',
        status: ItemStatus.unclaimed,
      ),
      FoundItem(
        id: 'item-4',
        title: 'Brown Leather Wallet',
        category: 'Personal',
        location: 'Science Lab Room 302',
        dateFound: now.subtract(const Duration(days: 9)),
        description:
            'Bifold brown leather wallet left at the back lab bench.',
        status: ItemStatus.unclaimed,
      ),
      FoundItem(
        id: 'item-5',
        title: 'Blue Hydroflask Water Bottle',
        category: 'Accessories',
        location: 'Athletic Fields',
        dateFound: now.subtract(const Duration(days: 16)),
        description:
            '32oz blue insulated water bottle with campus stickers.',
        status: ItemStatus.unclaimed,
      ),
      FoundItem(
        id: 'item-6',
        title: 'Sony Noise-Cancelling Headphones',
        category: 'Electronics',
        location: 'Student Union Study Lounge',
        dateFound: now.subtract(const Duration(days: 35)),
        description:
            'Wireless over-ear headphones inside a dark grey carrying case.',
        status: ItemStatus.unclaimed,
      ),
    ];

    for (final FoundItem item in starter) {
      await _itemsBox.put(item.id, item.toMap());
    }
    await _metaBox.put('seeded', true);
  }
}
