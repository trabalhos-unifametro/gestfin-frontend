import 'package:gestfin_frontend/services/config.dart';
import 'package:gestfin_frontend/services/constants.dart';

class UserService {
  final api = Api();

  Future<Response> findMyData() async {
    return api.get(routeUserMyData);
  }

  Future<Response> updateUserByColumn(String column, dynamic newValue) async {
    return api.put(routeUserUpdateByColumn, {
      'new_value': newValue,
      'column': column,
    });
  }

  Future<Response> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmNewPassword,
  }) async {
    return api.put(routeUserChangePassword, {
      'current_password': currentPassword,
      'new_password': newPassword,
      'confirm_new_password': confirmNewPassword,
    });
  }

  Future<Response> saveSalary(double salary) async {
    return api.put(routeUserSalary, {'salary': salary});
  }
}
