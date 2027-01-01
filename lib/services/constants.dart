import 'package:flutter/foundation.dart';

const bool isProduction = kReleaseMode;

const String _rawApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://apigestfin.rafaelleonan.com.br/api/v1',
);

final String urlAPIs = _rawApiBaseUrl.endsWith('/')
    ? _rawApiBaseUrl.substring(0, _rawApiBaseUrl.length - 1)
    : _rawApiBaseUrl;

// AUTHENTICATION ROUTES
const routeSignUp = '/auth/signup';
const routeLogin = '/auth/signin';
const routeGenerateCode = '/auth/generate_code';
const routeConfirmCode = '/auth/confirm_code';
const routeRecoverPassword = '/auth/recover_password';

// USER ROUTES
const routeUserMyData = '/user/my_data';
const routeUserUpdateByColumn = '/user/update_by_column';
const routeUserChangePassword = '/user/change_password';
const routeUserSalary = '/user/salary';

// EXPENSES & GOALS ROUTES
const routeExpenses = '/expenses';
const routeGoals = '/goals';
