import 'dart:convert';
import 'package:gestfin_frontend/services/constants.dart';
import 'package:gestfin_frontend/services/session.dart';
import 'package:http/http.dart' as http;

enum TypeResponse {
  error,
  success,
}

class Response {
  TypeResponse type;
  dynamic response;

  Response(this.type, this.response);
}

class Api {
  final JsonDecoder _decoder = const JsonDecoder();
  static const Duration _timeout = Duration(seconds: 65);

  Future<Map<String, String>> _buildHeaders() async {
    final String token = await Session.getToken();
    final Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token.isNotEmpty) {
      headers['Authorization'] =
          token.startsWith('Bearer ') ? token : 'Bearer $token';
    }
    return headers;
  }

  dynamic _decodeBody(String body) {
    if (body.isEmpty) return {};
    try {
      return _decoder.convert(body);
    } catch (_) {
      return body;
    }
  }

  Future<Response> post(String route, dynamic body) async {
    final url = Uri.parse('$urlAPIs$route');
    final headers = await _buildHeaders();
    try {
      final response = await http
          .post(url, body: jsonEncode(body), headers: headers)
          .timeout(_timeout);
      final decoded = _decodeBody(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return Response(TypeResponse.success, decoded);
      }
      return Response(TypeResponse.error, decoded);
    } catch (_) {
      return Response(TypeResponse.error, {
        'error': 'Não foi possível conectar ao servidor no momento.',
      });
    }
  }

  Future<Response> get(String route, {String? query, String? urlParams}) async {
    final url = Uri.parse('$urlAPIs$route${urlParams ?? ''}${query ?? ''}');
    final headers = await _buildHeaders();
    try {
      final response =
          await http.get(url, headers: headers).timeout(_timeout);
      final decoded = _decodeBody(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return Response(TypeResponse.success, decoded);
      }
      return Response(TypeResponse.error, decoded);
    } catch (_) {
      return Response(TypeResponse.error, {
        'error': 'Não foi possível conectar ao servidor no momento.',
      });
    }
  }

  Future<Response> put(String route, dynamic body) async {
    final url = Uri.parse('$urlAPIs$route');
    final headers = await _buildHeaders();
    try {
      final response = await http
          .put(url, body: jsonEncode(body), headers: headers)
          .timeout(_timeout);
      final decoded = _decodeBody(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return Response(TypeResponse.success, decoded);
      }
      return Response(TypeResponse.error, decoded);
    } catch (_) {
      return Response(TypeResponse.error, {
        'error': 'Não foi possível conectar ao servidor no momento.',
      });
    }
  }

  Future<Response> delete(String route) async {
    final url = Uri.parse('$urlAPIs$route');
    final headers = await _buildHeaders();
    try {
      final response =
          await http.delete(url, headers: headers).timeout(_timeout);
      final decoded = _decodeBody(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return Response(TypeResponse.success, decoded);
      }
      return Response(TypeResponse.error, decoded);
    } catch (_) {
      return Response(TypeResponse.error, {
        'error': 'Não foi possível conectar ao servidor no momento.',
      });
    }
  }
}
