import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/cart_item.dart';
import '../models/food_item.dart';
import '../models/food_order.dart';

class FirestoreStore {
  final FirebaseFirestore database;
  final String uid;

  FirestoreStore({required this.database, required this.uid});

  DocumentReference<Map<String, dynamic>> get profile =>
      database.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> get orders =>
      profile.collection('orders');

  Future<void> saveProfile(String email) async {
    await profile.set({'email': email}, SetOptions(merge: true));
  }

  Future<void> saveOrder(FoodOrder order) async {
    await orders.doc(order.number.toString()).set({
      'number': order.number,
      'pickupTime': Timestamp.fromDate(order.pickupTime),
      'items': [
        for (final item in order.items)
          {
            'name': item.food.name,
            'description': item.food.description,
            'price': item.food.price,
            'imagePath': item.food.imagePath,
            'quantity': item.quantity,
          },
      ],
    });
  }

  Stream<List<FoodOrder>> watchOrders() {
    return orders.orderBy('number', descending: true).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        final items = (data['items'] as List).map((item) {
          return CartItem(
            food: FoodItem(
              name: item['name'],
              description: item['description'],
              price: item['price'],
              imagePath: item['imagePath'],
            ),
            quantity: item['quantity'],
          );
        }).toList();
        return FoodOrder(
          number: data['number'],
          pickupTime: (data['pickupTime'] as Timestamp).toDate(),
          items: items,
        );
      }).toList();
    });
  }
}
