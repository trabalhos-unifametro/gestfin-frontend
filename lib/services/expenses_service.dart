import 'package:gestfin_frontend/services/config.dart';
import 'package:gestfin_frontend/services/constants.dart';

class ExpensesService {
  final api = Api();

  Future<Response> list({String? search}) async {
    final q = (search != null && search.trim().isNotEmpty)
        ? '?search=${Uri.encodeComponent(search.trim())}'
        : null;
    return api.get(routeExpenses, query: q);
  }

  Future<Response> create({
    required String name,
    required double value,
    String? monthYear,
  }) async {
    return api.post(routeExpenses, {
      'name': name.trim(),
      'value': value,
      if (monthYear != null) 'month_year': monthYear,
    });
  }

  Future<Response> update({
    required int id,
    required String name,
    required double value,
  }) async {
    return api.put('$routeExpenses/$id', {
      'name': name.trim(),
      'value': value,
    });
  }

  Future<Response> remove(int id) async {
    return api.delete('$routeExpenses/$id');
  }
}
