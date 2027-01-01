import 'package:gestfin_frontend/services/config.dart';
import 'package:gestfin_frontend/services/constants.dart';

class GoalsService {
  final api = Api();

  Future<Response> list({String? search}) async {
    final q = (search != null && search.trim().isNotEmpty)
        ? '?search=${Uri.encodeComponent(search.trim())}'
        : null;
    return api.get(routeGoals, query: q);
  }

  Future<Response> create({
    required String name,
    required double value,
    required double savedValue,
    required String deadlineDate,
  }) async {
    return api.post(routeGoals, {
      'name': name.trim(),
      'value': value,
      'saved_value': savedValue,
      'deadline_date': deadlineDate.trim(),
      'completed': savedValue >= value && value > 0,
    });
  }

  Future<Response> update({
    required int id,
    String? name,
    double? value,
    double? savedValue,
    String? deadlineDate,
    bool? completed,
  }) async {
    final Map<String, dynamic> body = {};
    if (name != null) body['name'] = name.trim();
    if (value != null) body['value'] = value;
    if (savedValue != null) body['saved_value'] = savedValue;
    if (deadlineDate != null) body['deadline_date'] = deadlineDate.trim();
    if (completed != null) body['completed'] = completed;
    return api.put('$routeGoals/$id', body);
  }

  Future<Response> remove(int id) async {
    return api.delete('$routeGoals/$id');
  }
}
