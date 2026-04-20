import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/store_model.dart';
import '../models/booking_model.dart';

class RentalProvider extends ChangeNotifier {
  final List<Store> _dummyItems = [
    Store(
      id: '1',
      name: 'Sony',
      description: 'Professional Mirrorless Camera',
      price: 250,
      imageUrl:
          'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?auto=format&fit=crop&w=500&q=60',
      category: 'Gadget',
    ),

    Store(
      id: '4',
      name: 'Nike Air Max',
      description: 'Running shoes',
      price: 45,
      imageUrl:
          'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=500&q=60',
      category: 'Shoes',
    ),
  ];

  final List<Store> _firestoreItems = [];
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String _searchQuery = '';

  String get searchQuery => _searchQuery;

  // Simple getter as requested: no complex logic here
  List<Store> get items => [..._dummyItems, ..._firestoreItems];

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  RentalProvider() {
    _fetchFirestoreStores();
  }

  // Changed to a simple get() to avoid multiple listeners/loops
  Future<void> _fetchFirestoreStores() async {
    try {
      final snapshot = await _firestore.collection('stores').get();
      _firestoreItems.clear();
      for (var doc in snapshot.docs) {
        _firestoreItems.add(Store.fromMap(doc.id, doc.data()));
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching stores: $e');
    }
  }

  Future<void> addStore(
    String name,
    String description,
    double price,
    String imageUrl,
    String category,
  ) async {
    try {
      await _firestore.collection('stores').add({
        'name': name,
        'description': description,
        'price': price,
        'imageUrl': imageUrl,
        'category': category,
      });
      // Refresh list after adding
      await _fetchFirestoreStores();
    } catch (e) {
      debugPrint('Error adding store: $e');
      rethrow;
    }
  }

  Future<void> addBooking(Map<String, dynamic> data) async {
    try {
      data['createdAt'] = FieldValue.serverTimestamp();
      data['status'] = 'Success';
      await _firestore.collection('bookings').add(data);
    } catch (e) {
      debugPrint('Error adding booking: $e');
      rethrow;
    }
  }

  Stream<List<Booking>> get userBookings {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);
    return _firestore
        .collection('bookings')
        .where('userId', isEqualTo: user.uid)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Booking.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<void> createBooking(
    String userId,
    Store product,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      await _firestore.collection('bookings').add({
        'userId': userId,
        'productId': product.id,
        'productName': product.name,
        'productPrice': product.price,
        'productImage': product.imageUrl,
        'startDate': startDate,
        'endDate': endDate,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error creating booking: $e');
      rethrow;
    }
  }
}
