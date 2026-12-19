import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campuseats/data/app_session.dart';
import 'package:campuseats/data/firestore_store.dart';
import 'package:campuseats/data/menu_items.dart';

void main() {
  test(
    'Saved orders survive a new session and belong to one student',
    () async {
      final database = FakeFirebaseFirestore();
      final store = FirestoreStore(database: database, uid: 'student-one');
      final session = AppSession(email: 'student@example.com', store: store);
      session.addFood(menuItems.first);
      session.addFood(menuItems.first);
      final order = await session.submitOrder(
        DateTime.now().add(const Duration(minutes: 30)),
      );
      expect(session.cart, isEmpty);
      expect((await store.profile.get()).data()?['email'], session.email);
      final restored = FirestoreStore(database: database, uid: 'student-one');
      final history = await restored.watchOrders().first;
      expect(history.single.number, order.number);
      expect(history.single.items.single.quantity, 2);
      expect(history.single.total, 170);
      final other = FirestoreStore(database: database, uid: 'student-two');
      expect(await other.watchOrders().first, isEmpty);
    },
  );
}
