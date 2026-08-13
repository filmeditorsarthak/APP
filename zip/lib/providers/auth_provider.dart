import 'dart:async';

import 'package:cinexa/models/user_model.dart';
import 'package:cinexa/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    _init();
  }

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService(FirebaseAuth.instance);

  UserModel? _currentUser;
  bool _isLoading = true;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  StreamSubscription<User?>? _authSub;

  void _init() {
    _authSub = _auth.authStateChanges().listen((user) async {
      _isLoading = true;
      notifyListeners();

      if (user == null) {
        _currentUser = null;
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        return;
      }

      try {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        if (!doc.exists) {
          _currentUser = null;
        } else {
          _currentUser = UserModel.fromFirestore(doc);
        }
      } catch (_) {
        _currentUser = null;
      }

      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> login({required String email, required String password}) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final credential = await _authService.login(email: email, password: password);
      final doc = await _firestore.collection('users').doc(credential.user!.uid).get();
      if (!doc.exists) {
        _currentUser = null;
        _errorMessage = 'Account not found. Please contact support.';
        notifyListeners();
        return;
      }
      _currentUser = UserModel.fromFirestore(doc);
      notifyListeners();
    } on AuthServiceException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Something went wrong. Please try again.';
      notifyListeners();
    }
  }

  Future<void> signUpClient({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final credential = await _authService.signUpClient(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );

      final uid = credential.user!.uid;
      final userModel = UserModel(
        id: uid,
        name: name.trim(),
        email: email.trim(),
        phone: phone.trim(),
        role: 'client',
        paymentEnabled: false,
        createdAt: DateTime.now(),
        photoUrl: null,
      );

      await _firestore.collection('users').doc(uid).set({
        ...userModel.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      final doc = await _firestore.collection('users').doc(uid).get();
      _currentUser = UserModel.fromFirestore(doc);
      notifyListeners();
    } on AuthServiceException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Unable to create your account. Please try again.';
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
