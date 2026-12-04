import 'dart:io';

import 'package:campus_lost_and_found/main.dart';
import 'package:campus_lost_and_found/models.dart';
import 'package:campus_lost_and_found/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDir;
  late LostFoundStore store;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lost_found_test_');
    store = await LostFoundStore.openForTest(tempDir.path);
  });

  tearDown(() async {
    await Hive.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('LostFoundStore & Filters', () {
    test('seeds the 6 wireframe items on first launch', () {
      expect(store.items.length, 6);
      expect(store.activeItems.length, 6);
      expect(
        store.items.any((FoundItem i) => i.title == 'Black Backpack'),
        isTrue,
      );
      expect(
        store.items.any((FoundItem i) => i.title == 'iPhone 15 Pro'),
        isTrue,
      );
    });

    test('filters items by keyword, category, and date range', () {
      final List<FoundItem> sony = store.items
          .where(
            (FoundItem i) => i.matches(
              query: 'sony',
              categoryFilter: 'Electronics',
              locationFilter: 'All Locations',
              dateFilter: 'All Dates',
            ),
          )
          .toList();

      expect(sony.length, 1);
      expect(sony.first.title, 'Sony Noise-Cancelling Headphones');

      final List<FoundItem> last7Days = store.items
          .where(
            (FoundItem i) => i.matches(
              query: '',
              categoryFilter: 'All Categories',
              locationFilter: 'All Locations',
              dateFilter: 'Last 7 Days',
            ),
          )
          .toList();
      expect(last7Days.length, 3);
    });

    test('supports claim submission and staff approval', () async {
      final FoundItem backpack = store.items.firstWhere(
        (FoundItem i) => i.title == 'Black Backpack',
      );

      final ClaimRequest claim = ClaimRequest(
        id: 'claim-1',
        itemId: backpack.id,
        itemTitle: backpack.title,
        claimantName: 'Alex Santos',
        studentIdNumber: '2024-00123',
        proofDescription: 'Blue keychain inside the front pocket.',
        idFileName: 'student_id.png',
        submittedAt: DateTime.now(),
        status: ClaimStatus.pending,
      );

      await store.submitClaim(claim);
      expect(store.findItem(backpack.id)?.status, ItemStatus.pendingClaim);
      expect(store.pendingClaims.length, 1);

      expect(store.loginStaff('wrong@campus.edu', 'bad'), isFalse);
      expect(
        store.loginStaff(
          LostFoundStore.demoStaffEmail,
          LostFoundStore.demoStaffPin,
        ),
        isTrue,
      );

      await store.approveClaim(claim.id);
      expect(store.findItem(backpack.id)?.status, ItemStatus.claimed);
      expect(store.pendingClaims, isEmpty);
      expect(store.claimedItems.length, 1);
    });

    test('rejecting a claim returns item to unclaimed', () async {
      final FoundItem wallet = store.items.firstWhere(
        (FoundItem i) => i.title == 'Brown Leather Wallet',
      );

      final ClaimRequest claim = ClaimRequest(
        id: 'claim-2',
        itemId: wallet.id,
        itemTitle: wallet.title,
        claimantName: 'Jamie Cruz',
        studentIdNumber: '2024-00456',
        proofDescription: 'Contains a library card and bus pass.',
        idFileName: 'id.pdf',
        submittedAt: DateTime.now(),
        status: ClaimStatus.pending,
      );

      await store.submitClaim(claim);
      await store.rejectClaim(claim.id);

      expect(store.findItem(wallet.id)?.status, ItemStatus.unclaimed);
      expect(store.claims.first.status, ClaimStatus.rejected);
    });
  });

  group('Screens & Validation', () {
    testWidgets('navigates across all 4 tabs and validates Log Item form', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(CampusLostAndFoundApp(store: store));
      await tester.pumpAndSettle();

      expect(find.text('Campus Lost & Found'), findsOneWidget);
      expect(find.text('CURRENTLY LOGGED: 6 ACTIVE ITEMS'), findsOneWidget);
      expect(find.text('Black Backpack'), findsOneWidget);

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text('Active Items'), findsOneWidget);

      await tester.tap(find.text('Log Item'));
      await tester.pumpAndSettle();
      expect(find.text('Log a Found Item'), findsOneWidget);

      final Finder submitBtn = find.text('Submit Found Item');
      await tester.ensureVisible(submitBtn);
      await tester.pumpAndSettle();
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(
        find.text('Enter an item name (at least 3 characters).'),
        findsOneWidget,
      );
      expect(find.text('Specify where the item was found.'), findsOneWidget);

      await tester.tap(find.text('Staff'));
      await tester.pumpAndSettle();
      expect(find.text('Staff Portal Log In'), findsOneWidget);
    });

    testWidgets('claim modal validates required fields and ID upload', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(CampusLostAndFoundApp(store: store));
      await tester.pumpAndSettle();

      final Finder claimBtn = find.text('Claim Item').first;
      await tester.ensureVisible(claimBtn);
      await tester.pumpAndSettle();
      await tester.tap(claimBtn);
      await tester.pumpAndSettle();

      expect(find.text('Submit Claim Verification'), findsOneWidget);

      final Finder submitClaimBtn = find.text('Submit Claim');
      await tester.ensureVisible(submitClaimBtn);
      await tester.pumpAndSettle();
      await tester.tap(submitClaimBtn);
      await tester.pumpAndSettle();

      expect(find.text('Enter your full name.'), findsOneWidget);
      expect(
        find.text('Please upload your Student ID verification file.'),
        findsOneWidget,
      );
    });
  });
}
