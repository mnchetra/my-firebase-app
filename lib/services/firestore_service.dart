import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- Products CRUD ---
  Stream<QuerySnapshot> getProductsStream() {
    return _db
        .collection('products')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> addProduct(String name, double price, String imageUrl) {
    return _db.collection('products').add({
      'name': name.trim(),
      'price': price,
      'imageUrl': imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateProduct(
    String id,
    String name,
    double price,
    String imageUrl,
  ) {
    return _db.collection('products').doc(id).update({
      'name': name.trim(),
      'price': price,
      'imageUrl': imageUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteProduct(String id) {
    return _db.collection('products').doc(id).delete();
  }

  Future<void> seedSampleProducts() async {
    final samples = [
      {
        'name': 'Wireless Headphones',
        'price': 59.99,
        'imageUrl': 'https://picsum.photos/seed/headphones/300/300',
      },
      {
        'name': 'Mechanical Keyboard',
        'price': 89.50,
        'imageUrl': 'https://picsum.photos/seed/keyboard/300/300',
      },
      {
        'name': 'Smart Watch',
        'price': 129.00,
        'imageUrl': 'https://picsum.photos/seed/smartwatch/300/300',
      },
      {
        'name': 'Running Sneakers',
        'price': 74.25,
        'imageUrl': 'https://picsum.photos/seed/sneakers/300/300',
      },
    ];

    final batch = _db.batch();
    final col = _db.collection('products');

    for (final item in samples) {
      batch.set(col.doc(), {
        ...item,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }

  // --- Orders CRUD ---
  Stream<QuerySnapshot> getMyOrdersStream() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return _db.collection('orders').where('userId', isEqualTo: uid).snapshots();
  }

  Future<void> placeOrder(String productId, String productName, double total) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _db.collection('orders').add({
      'userId': uid,
      'productId': productId,
      'productName': productName,
      'total': total,
      'status': 'Pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateOrderStatus(String orderId, String status) {
    return _db.collection('orders').doc(orderId).update({'status': status});
  }

  Future<void> deleteOrder(String orderId) {
    return _db.collection('orders').doc(orderId).delete();
  }

  Future<void> importFromFakeStoreApi({int limit = 10}) async {
    final res = await http.get(
      Uri.parse('https://fakestoreapi.com/products?limit=$limit'),
    );

    if (res.statusCode != 200) {
      throw Exception('Failed to load Fake Store API (${res.statusCode})');
    }

    final List<dynamic> items = jsonDecode(res.body);
    final batch = _db.batch();
    final col = _db.collection('products');

    for (final item in items) {
      batch.set(col.doc(), {
        'name': item['title'] ?? 'Product',
        'price': (item['price'] as num?)?.toDouble() ?? 0.0,
        'imageUrl': item['image'] ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }
}
