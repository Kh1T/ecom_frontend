import '../models/user_model.dart';

class AuthProvider {
  /// Returns the local demo profile. No network request is made.
  Future<UserModel> getCurrentUser() async {
    return UserModel(
      id: 1,
      email: 'demo@ecom.local',
      firstName: 'Demo',
      lastName: 'User',
      role: 'CUSTOMER',
    );
  }
}
