// ============================================================================
// Provider: AuthProvider
// Purpose: Manages user Authentication state (Register, Login, Logout)
// State Management: Flutter Provider (ChangeNotifier)
// Storage: Hive database ('users_box')
// ============================================================================

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/user_model.dart';
import '../services/hive_service.dart';

class AuthProvider extends ChangeNotifier {
  // Currently logged-in user instance (null if no active session)
  UserModel? _currentUser;

  // Loading indicator flag for async operations
  bool _isLoading = false;

  // Holds error messages to present to the user via SnackBar
  String? _errorMessage;

  // --------------------------------------------------------------------------
  // Getters
  // --------------------------------------------------------------------------
  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // --------------------------------------------------------------------------
  // 1. REGISTER OPERATION (Saves new user into Hive Box)
  // --------------------------------------------------------------------------
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final Box usersBox = HiveService.getUsersBox();
      final cleanEmail = email.trim().toLowerCase();

      // Check if an account already exists with this email
      if (usersBox.containsKey(cleanEmail)) {
        _errorMessage = 'An account with this email already exists!';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Create new user model
      final newUser = UserModel(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        name: name.trim(),
        email: cleanEmail,
        password: password,
      );

      // Save user to Hive: Key = cleanEmail, Value = user Map
      await usersBox.put(cleanEmail, newUser.toMap());

      // Set logged-in session
      _currentUser = newUser;
      _isLoading = false;
      _errorMessage = null;

      // Broadcast update to listening widgets
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Registration error: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // --------------------------------------------------------------------------
  // 2. LOGIN OPERATION (Verifies credentials against Hive Box)
  // --------------------------------------------------------------------------
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final Box usersBox = HiveService.getUsersBox();
      final cleanEmail = email.trim().toLowerCase();

      // Check if user exists in Hive box
      if (!usersBox.containsKey(cleanEmail)) {
        _errorMessage = 'No account found with this email!';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Retrieve user raw Map from Hive
      final dynamic rawData = usersBox.get(cleanEmail);

      if (rawData is Map) {
        final user = UserModel.fromMap(rawData);

        // Verify password
        if (user.password == password) {
          _currentUser = user;
          _isLoading = false;
          _errorMessage = null;
          notifyListeners();
          return true;
        } else {
          _errorMessage = 'Incorrect password! Please try again.';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      } else {
        _errorMessage = 'Corrupted user data in local database.';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Login error: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // --------------------------------------------------------------------------
  // 3. LOGOUT OPERATION (Clears session)
  // --------------------------------------------------------------------------
  void logout() {
    _currentUser = null;
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }
}
