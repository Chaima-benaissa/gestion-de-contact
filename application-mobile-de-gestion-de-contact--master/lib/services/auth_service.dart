import 'package:flutter/material.dart';
import 'db_service.dart';

class UserModel {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String role;
  final String dob;

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    required this.dob,
  });

  factory UserModel.fromMap(Map<String, dynamic> m) => UserModel(
    id: m['id'] as int,
    firstName: m['firstName'] ?? '',
    lastName: m['lastName'] ?? '',
    email: m['email'] ?? '',
    role: m['role'] ?? 'user',
    dob: m['dob'] ?? '',
  );
}

class AuthService with ChangeNotifier {
  UserModel? _currentUser;
  bool isLoading = false;

  UserModel? get currentUser => _currentUser;

  Future<String?> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required DateTime dob,
  }) async {
    isLoading = true;
    notifyListeners();
    try {
      final existing = await DBService.instance.getUserByEmail(email);
      if (existing != null) {
        isLoading = false;
        notifyListeners();
        return 'Email déjà utilisé';
      }
      final pwHash = DBService.instance.hashPassword(password);
      final id = await DBService.instance.createUser({
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'passwordHash': pwHash,
        'dob': dob.toIso8601String(),
        'role': 'user',
        'createdAt': DateTime.now().toIso8601String(),
      });
      final userMap = await DBService.instance.getUserById(id);
      if (userMap != null) {
        _currentUser = UserModel.fromMap(userMap);
        isLoading = false;
        notifyListeners();
        return null;
      } else {
        isLoading = false;
        notifyListeners();
        return 'Impossible de créer l\'utilisateur';
      }
    } catch (e) {
      isLoading = false;
      notifyListeners();
      return e.toString();
    }
  }

  Future<String?> signIn(String email, String password) async {
    isLoading = true;
    notifyListeners();
    try {
      final user = await DBService.instance.getUserByEmail(email);
      if (user == null) {
        isLoading = false;
        notifyListeners();
        return 'Utilisateur introuvable';
      }
      final hash = DBService.instance.hashPassword(password);
      if (hash != (user['passwordHash'] as String)) {
        isLoading = false;
        notifyListeners();
        return 'Mot de passe incorrect';
      }
      _currentUser = UserModel.fromMap(user);
      isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      isLoading = false;
      notifyListeners();
      return e.toString();
    }
  }

  void signOut() {
    _currentUser = null;
    notifyListeners();
  }
}
