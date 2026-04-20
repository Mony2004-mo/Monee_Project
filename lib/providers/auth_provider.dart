import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  User? _user;
  Map<String, dynamic>? _profile;

  User? get user => _user;
  Map<String, dynamic>? get profile => _profile;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    _auth.authStateChanges().listen((User? user) {
      _user = user;
      if (user != null) {
        _fetchProfile(user.uid);
      } else {
        _profile = null;
      }
      notifyListeners();
    });
  }

  Future<void> _fetchProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      _profile = doc.data();
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> register(String email, String password, {String? username}) async {
    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      if (credential.user != null) {
        await _firestore.collection('users').doc(credential.user!.uid).set({
          'username': username ?? '',
          'email': email,
          'phoneNumber': '',
          'address': '',
          'profilePic': '',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateProfile({String? username, String? phoneNumber, String? address, String? profilePic}) async {
    if (_user == null) return;
    try {
      Map<String, dynamic> data = {};
      if (username != null) data['username'] = username;
      if (phoneNumber != null) data['phoneNumber'] = phoneNumber;
      if (address != null) data['address'] = address;
      if (profilePic != null) data['profilePic'] = profilePic;
      
      await _firestore.collection('users').doc(_user!.uid).set(
        data,
        SetOptions(merge: true),
      );
      // Refresh profile after update
      await _fetchProfile(_user!.uid);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
