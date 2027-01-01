import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gestfin_frontend/views/expenses/index.dart';
import 'package:gestfin_frontend/views/not_found/index.dart';
import 'package:gestfin_frontend/views/splash/index.dart';
import 'package:go_router/go_router.dart';
import '../services/session.dart';
import '../views/auth/login.dart';
import '../views/auth/recover_password.dart';
import '../views/basic-method/index.dart';
import '../views/goals/index.dart';
import '../views/homepage/about.dart';
import '../views/homepage/index.dart';
import '../views/homepage/investment_market.dart';
import '../views/investment-suggestions/index.dart';
import '../views/my-data/change_password.dart';
import '../views/my-data/index.dart';
import '../views/testes/cripto_2.dart';
import '../views/testes/teste1.dart';


final router = GoRouter(
  initialLocation: kIsWeb ? '/' : '/splash',
  errorBuilder: (context, state) => const NotFoundPage(),
  routes: [
    if (!kIsWeb)
      GoRoute(
        name: 'SplashPage',
        path: '/splash',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const SplashPage(),
          transitionDuration: const Duration(milliseconds: 300),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
    GoRoute(
      name: 'HomePage',
      path: '/',
      pageBuilder: (context, state) => kIsWeb
          ? NoTransitionPage(key: state.pageKey, child: const HomePage())
          : CustomTransitionPage(
              key: state.pageKey,
              child: const HomePage(),
              transitionDuration: const Duration(milliseconds: 380),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
            ),
      routes: [
        GoRoute(
          name: 'ExpensesPage',
          path: 'organizar-despesas',
          builder: (context, state) => const ExpensesPage(),
        ),
        GoRoute(
          name: 'GoalsPage',
          path: 'meus-objetivos',
          builder: (context, state) => const GoalsPage(),
        ),
        GoRoute(
          name: 'InvestmentSuggestionsPage',
          path: 'investimentos',
          builder: (context, state) => const InvestmentSuggestionsPage(),
        ),
        GoRoute(
          name: 'BasicMethodPage',
          path: 'metodo-basico',
          builder: (context, state) => const BasicMethodPage(),
        ),
        GoRoute(
          name: 'AboutPage',
          path: 'sobre',
          builder: (context, state) => const AboutPage(),
        ),
        GoRoute(
          name: 'InvestmentmarketPage',
          path: 'mercado-de-investimento',
          builder: (context, state) => const InvestmentmarketPage(),
        ),
        GoRoute(
          name: 'MyDataPage',
          path: 'meus-dados',
          builder: (context, state) => const MyDataPage(),
        ),
        GoRoute(
          name: 'ChangePasswordPage',
          path: 'redefinir-senha',
          builder: (context, state) => const ChangePasswordPage(),
        ),
        if (!kReleaseMode) ...[
          GoRoute(
            name: 'Teste1',
            path: 'teste-1',
            builder: (context, state) => Teste1(),
          ),
          GoRoute(
            name: 'CryptoPricesScreen',
            path: 'teste-2',
            builder: (context, state) => CryptoPricesScreen(),
          ),
        ],
    ]
    ),
    GoRoute(
      name: 'AuthPages',
      path: '/auth',
      redirect: (context, state) async {
        if (await Session.isLoggedIn()) {
          return '/';
        }
        return state.fullPath;
      },
      routes: [
        GoRoute(
          name: 'LoginPage',
          path: 'login',
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          name: 'RecoverPasswordPage',
          path: 'recuperar-senha',
          builder: (context, state) => const RecoverPasswordPage(),
        ),
      ]
    ),
  ],
);