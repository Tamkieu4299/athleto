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
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final session = await client.register(email, password, displayName, phoneNumber: phoneNumber);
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

  void useLocalDemo() {
    _accessToken = 'local-demo-token';
    _user = {
      'id': 'local_demo_user',
      'email': 'demo@athleto.app',
      'phone_number': '555-000-0000',
      'role': 'standard_user',
    };
    _profile = {
      'id': 'local_demo_profile',
      'user_id': 'local_demo_user',
      'display_name': 'Athleto Demo',
      'bio': 'Coach, player, and session host',
      'avatar_url': null,
      'location': null,
      'sports': <String>[],
      'missions': <Map<String, dynamic>>[],
      'achievements': <Map<String, dynamic>>[],
      'media_items': <Map<String, dynamic>>[],
      'review_history': <Map<String, dynamic>>[],
      'created_at': null,
    };
    _isAuthenticated = true;
    _errorMessage = null;
    notifyListeners();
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
