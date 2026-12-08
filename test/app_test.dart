import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found/models/item_report.dart';
import 'package:lost_and_found/services/storage.dart';
import 'package:lost_and_found/services/validators.dart';
import 'package:shared_preferences/shared_preferences.dart';

ItemReport _item(String name, String type, String cat,
        {String loc = 'Library',
        String desc = 'desc',
        String owner = 'u1',
        bool resolved = false}) =>
    ItemReport(
      id: name,
      type: type,
      name: name,
      description: desc,
      category: cat,
      date: DateTime(2026, 1, 1),
      location: loc,
      ownerId: owner,
      ownerName: 'Test',
      createdAt: DateTime.now(),
      contact: 'test@x.com',
      resolved: resolved,
    );

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Storage.init();
  });

  group('Epic 1 - registration, login, logout', () {
    test('validators reject bad input', () {
      expect(Validators.name(''), isNotNull);
      expect(Validators.email('bad'), isNotNull);
      expect(Validators.email('a@b.com'), isNull);
      expect(Validators.password('abc'), isNotNull);
      expect(Validators.password('abcdef'), isNotNull);
      expect(Validators.password('abc123'), isNull);
      expect(Validators.confirm('x', 'y'), isNotNull);
    });

    test('register, duplicate email, login, logout', () async {
      expect(await AuthService.register(
          name: 'Ali', email: 'ali@x.com', password: 'abc123'), isNull);
      expect(await AuthService.register(
          name: 'Ali', email: 'ALI@x.com', password: 'abc123'), isNotNull);
      expect(await AuthService.login('ali@x.com', 'wrong1'), isNull);
      expect(await AuthService.login('ali@x.com', 'abc123'), isNotNull);
      expect(AuthService.currentUser()?.email, 'ali@x.com');
      await AuthService.logout();
      expect(AuthService.currentUser(), isNull);
    });
  });

  group('Epic 2 - item reporting', () {
    test('saves lost and found reports with contact info', () async {
      expect(await Storage.addItem(_item('Wallet', 'lost', 'Wallet & Cards')), true);
      expect(await Storage.addItem(_item('Keys', 'found', 'Keys')), true);
      final items = Storage.items();
      expect(items.length, 2);
      expect(items.where((i) => i.isLost).length, 1);
      expect(items.first.contact, 'test@x.com');
    });
  });

  group('Epic 3 - listing, search, filtering', () {
    final items = [
      _item('Black Wallet', 'lost', 'Wallet & Cards', loc: 'Cafeteria'),
      _item('Car Keys', 'found', 'Keys', loc: 'Parking'),
      _item('iPhone', 'lost', 'Electronics', desc: 'blue case'),
      _item('Laptop', 'found', 'Electronics', resolved: true),
    ];

    test('search by keyword', () {
      expect(filterItems(items, query: 'wallet').length, 1);
      expect(filterItems(items, query: 'parking').length, 1);
      expect(filterItems(items, query: 'blue').length, 1);
      expect(filterItems(items, query: 'zzz').length, 0);
    });

    test('filter by type, category and status', () {
      expect(filterItems(items, type: 'lost').length, 2);
      expect(filterItems(items, type: 'found').length, 2);
      expect(filterItems(items, category: 'Electronics').length, 2);
      expect(filterItems(items, status: 'active').length, 3);
      expect(filterItems(items, status: 'resolved').length, 1);
    });
  });

  group('Epic 4 - contact and resolution', () {
    test('contact validator accepts email or phone only', () {
      expect(Validators.contact(''), isNotNull);
      expect(Validators.contact('nope'), isNotNull);
      expect(Validators.contact('a@b'), isNotNull);
      expect(Validators.contact('a@b.com'), isNull);
      expect(Validators.contact('+92 300 1234567'), isNull);
    });

    test('only the owner can resolve; status is saved', () async {
      await Storage.addItem(_item('Wallet', 'lost', 'Wallet & Cards'));
      expect(await Storage.markResolved('Wallet', 'someone-else'), isNull);
      expect(Storage.items().first.resolved, false);

      final updated = await Storage.markResolved('Wallet', 'u1');
      expect(updated, isNotNull);
      expect(updated!.resolved, true);
      expect(Storage.items().first.resolved, true);
      expect(Storage.items().first.resolvedAt, isNotNull);

      // cannot resolve twice
      expect(await Storage.markResolved('Wallet', 'u1'), isNull);
    });
  });
}
