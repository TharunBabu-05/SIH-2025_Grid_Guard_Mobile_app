import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  UserProfile? _userProfile;
  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _firebaseAvailable = false;

  UserProfile? get userProfile => _userProfile;
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;
  bool get isEngineer => _userProfile?.isEngineer ?? false;
  bool get firebaseAvailable => _firebaseAvailable;

  AuthProvider() {
    _initializeFirebaseListener();
  }

  void _initializeFirebaseListener() {
    try {
      // Check if Firebase is initialized
      Firebase.app();
      _firebaseAvailable = true;
      
      // Only listen to auth changes if Firebase is available
      _authService.authStateChanges.listen((User? user) {
        _currentUser = user;
        if (user != null) {
          _loadUserProfile(user.uid);
        } else {
          _userProfile = null;
        }
        notifyListeners();
      });
    } catch (e) {
      // Firebase not initialized - running in development mode
      _firebaseAvailable = false;
      debugPrint('AuthProvider: Firebase not available, running in dev mode');
    }
  }

  Future<void> _loadUserProfile(String uid) async {
    _userProfile = await _authService.getUserProfile(uid);
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    if (!_firebaseAvailable) {
      _errorMessage = 'Firebase not configured. Use "Go to Dashboard" for development mode.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.signIn(email, password);
      
      if (result['success']) {
        _currentUser = result['user'];
        _userProfile = result['profile'];
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['error'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'An unexpected error occurred';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp(
    String email,
    String password,
    String displayName,
    bool isEngineer,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.signUp(
        email,
        password,
        displayName,
        isEngineer,
      );

      if (result['success']) {
        _currentUser = result['user'];
        _userProfile = result['profile'];
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['error'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'An unexpected error occurred';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _currentUser = null;
    _userProfile = null;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
