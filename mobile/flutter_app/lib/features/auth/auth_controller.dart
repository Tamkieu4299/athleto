import 'package:flutter/foundation.dart';

import '../../services/api_client.dart';

class AuthController extends ChangeNotifier {
  bool _isAuthenticated = false;
  bool _isBusy = false;
  String? _errorMessage;
  String? _accessToken;
  Map<String, dynamic>? _user;
  Map<String, dynamic>? _profile;

  bool get isAuthenticated => _isAuthenticated;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;
  String? get accessToken => _accessToken;
  Map<String, dynamic>? get user => _user;
  Map<String, dynamic>? get profile => _profile;
  String get userRole => (_user?['role'] as String?) ?? 'standard_user';
  bool get isManager => userRole == 'court_manager' || userRole == 'venue_owner' || userRole == 'admin';
  bool get isCoach => userRole == 'coach';

  Future<bool> login(ApiClient client, String email, String password) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final session = await client.login(email, password);
      _accessToken = session.accessToken;
      _user = session.user;
      _profile = session.profile;
      _isAuthenticated = true;
      return true;
    } on HttpException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      debugPrint('AuthController.login error: $e');
      _errorMessage = 'Could not connect to server';
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<bool> register(ApiClient client, String email, String password, String displayName, {String? phoneNumber}) async {
    return registerWithRole(client, email, password, displayName, phoneNumber: phoneNumber);
  }

  Future<bool> registerWithRole(ApiClient client, String email, String password, String displayName, {String? phoneNumber, String? role}) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final session = await client.registerWithRole(email, password, displayName, phoneNumber: phoneNumber, role: role);
      _accessToken = session.accessToken;
      _user = session.user;
      _profile = session.profile;
      _isAuthenticated = true;
      return true;
    } on HttpException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      debugPrint('AuthController.register error: $e');
      _errorMessage = 'Could not connect to server';
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  void signOut() {
    _isAuthenticated = false;
    _accessToken = null;
    _user = null;
    _profile = null;
    _errorMessage = null;
    notifyListeners();
  }
}
