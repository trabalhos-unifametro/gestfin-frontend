import 'package:gestfin_frontend/services/config.dart';
import 'package:gestfin_frontend/services/constants.dart';

class AuthenticationService {
  final api = Api();

  Future<Response> login(String email, String password) async {
    return api.post(routeLogin, {
      'email': email.trim(),
      'password': password,
    });
  }

  Future<Response> signUp({
    required String email,
    required String password,
    String? gender,
    String? dateBirth,
  }) async {
    return api.post(routeSignUp, {
      'email': email.trim(),
      'password': password,
      'gender': gender ?? '',
      'date_birth': dateBirth ?? '',
    });
  }

  Future<Response> generateRecoverCode(String email) async {
    return api.post(routeGenerateCode, {
      'email': email.trim(),
    });
  }

  Future<Response> confirmRecoverCode(String email, String code) async {
    return api.post(routeConfirmCode, {
      'email': email.trim(),
      'code_recovery': code.trim(),
    });
  }

  Future<Response> recoverPassword({
    required String email,
    required String code,
    required String newPassword,
    required String confirmNewPassword,
  }) async {
    return api.put(routeRecoverPassword, {
      'email': email.trim(),
      'code_recovery': code.trim(),
      'new_password': newPassword,
      'confirm_new_password': confirmNewPassword,
    });
  }
}
