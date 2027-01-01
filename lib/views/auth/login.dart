import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestfin_frontend/services/session.dart';
import 'package:gestfin_frontend/utils/app_colors.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import '../../providers/index.dart';
import '../../services/authentication_service.dart';
import '../../services/config.dart';
import '../../utils/alerts.dart';
import '../../widgets/components/button.dart';
import '../../widgets/components/input.dart';
import '../../widgets/components/select.dart';

/// Formata datas brasileiras no padrão DD/MM/AAAA com suporte limpo a Backspace no Web e Android.
class _BrazilianDateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String rawDigits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    final String digits =
        rawDigits.length > 8 ? rawDigits.substring(0, 8) : rawDigits;

    final int selectionEnd =
        newValue.selection.end.clamp(0, newValue.text.length);
    final int digitsBeforeCursor = newValue.text
        .substring(0, selectionEnd)
        .replaceAll(RegExp(r'[^0-9]'), '')
        .length
        .clamp(0, digits.length);

    final StringBuffer formatted = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i == 2 || i == 4) {
        formatted.write('/');
      }
      formatted.write(digits[i]);
    }

    int cursorOffset = digitsBeforeCursor;
    if (digitsBeforeCursor > 4) {
      cursorOffset += 2;
    } else if (digitsBeforeCursor > 2) {
      cursorOffset += 1;
    }
    final String resultText = formatted.toString();
    cursorOffset = cursorOffset.clamp(0, resultText.length);

    return TextEditingValue(
      text: resultText,
      selection: TextSelection.collapsed(offset: cursorOffset),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController email = TextEditingController();
  final TextEditingController emailRegister = TextEditingController();
  final TextEditingController genderRegister = TextEditingController();
  final TextEditingController dateBirthRegister = TextEditingController();
  final TextEditingController password = TextEditingController();
  final TextEditingController passwordRegister = TextEditingController();

  final FocusNode _loginEmailFocus = FocusNode();
  final FocusNode _loginPasswordFocus = FocusNode();
  final FocusNode _registerEmailFocus = FocusNode();
  final FocusNode _registerPasswordFocus = FocusNode();
  final FocusNode _registerDateFocus = FocusNode();

  final TextInputFormatter _dateFormatter = _BrazilianDateInputFormatter();

  bool _isRegisterTab = false;
  String? _dateError;
  String? selectedValue;
  bool togglePassword = true;
  bool togglePasswordRegister = true;
  bool remember = false;
  bool disabledBtn = false;
  bool disabledBtnRegister = false;
  late AuthenticationService authService = AuthenticationService();
  final List<String> genders = ['Masculino', 'Feminino'];
  late AppState appState;

  static const SystemUiOverlayStyle _overlayStyle = SystemUiOverlayStyle(
    statusBarColor: AppColors.primary,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: AppColors.primary,
    systemNavigationBarIconBrightness: Brightness.light,
    systemNavigationBarDividerColor: Colors.transparent,
  );

  @override
  void initState() {
    appState = Provider.of<AppState>(context, listen: false);
    dateBirthRegister.addListener(_onDateChanged);
    super.initState();
  }

  @override
  void dispose() {
    dateBirthRegister.removeListener(_onDateChanged);
    email.dispose();
    password.dispose();
    emailRegister.dispose();
    genderRegister.dispose();
    dateBirthRegister.dispose();
    passwordRegister.dispose();
    _loginEmailFocus.dispose();
    _loginPasswordFocus.dispose();
    _registerEmailFocus.dispose();
    _registerPasswordFocus.dispose();
    _registerDateFocus.dispose();
    super.dispose();
  }

  void _onDateChanged() {
    final text = dateBirthRegister.text.trim();
    if (text.isEmpty) {
      if (_dateError != null) setState(() => _dateError = null);
      return;
    }
    if (text.length == 10) {
      final err = _validateBrazilianDate(text);
      if (err != _dateError) setState(() => _dateError = err);
    } else if (_dateError != null) {
      setState(() => _dateError = null);
    }
  }

  /// Valida se a data no formato DD/MM/AAAA existe de fato no calendário e não está no futuro.
  String? _validateBrazilianDate(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final match = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(trimmed);
    if (match == null) {
      return 'Informe a data completa no formato DD/MM/AAAA.';
    }
    final int day = int.parse(match.group(1)!);
    final int month = int.parse(match.group(2)!);
    final int year = int.parse(match.group(3)!);
    final DateTime now = DateTime.now();

    if (month < 1 || month > 12) {
      return 'Mês inválido. Use valores entre 01 e 12.';
    }
    if (year < 1900 || year > now.year) {
      return 'Ano inválido. Informe um ano entre 1900 e ${now.year}.';
    }
    if (day < 1 || day > 31) {
      return 'Dia inválido para o mês informado.';
    }

    final DateTime candidate = DateTime(year, month, day);
    if (candidate.year != year ||
        candidate.month != month ||
        candidate.day != day) {
      return 'Data inexistente no calendário.';
    }
    if (candidate.isAfter(DateTime(now.year, now.month, now.day))) {
      return 'A data de nascimento não pode ser futura.';
    }
    return null;
  }

  void _switchTab(bool register) {
    if (_isRegisterTab == register) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isRegisterTab = register;
      _dateError = null;
    });
  }

  void changeTogglePassword() {
    setState(() => togglePassword = !togglePassword);
  }

  void changeTogglePasswordRegister() {
    setState(() => togglePasswordRegister = !togglePasswordRegister);
  }

  Color getColorCheckbox(Set<WidgetState> states) {
    const Set<WidgetState> interactiveStates = <WidgetState>{
      WidgetState.pressed,
      WidgetState.hovered,
      WidgetState.focused,
    };
    if (states.any(interactiveStates.contains)) {
      return Colors.white70;
    }
    return Colors.white60;
  }

  void onChangedSelect(String? value) {
    setState(() => selectedValue = value);
  }

  void changeDisabledBtnLogin(bool value) {
    if (!mounted) return;
    setState(() => disabledBtn = value);
  }

  void changeDisabledBtnRegister(bool value) {
    if (!mounted) return;
    setState(() => disabledBtnRegister = value);
  }

  String _extractError(dynamic res) {
    if (res is Map && res['error'] != null) return res['error'].toString();
    return res?.toString() ?? 'Ocorreu um erro!';
  }

  void signUp() async {
    if (emailRegister.text.trim().isEmpty || passwordRegister.text.isEmpty) {
      Alert.show(
        context,
        'Informe e-mail e senha para cadastrar!',
        type: TypeAlert.error,
      );
      return;
    }

    if (dateBirthRegister.text.trim().isNotEmpty) {
      final dateValidationError =
          _validateBrazilianDate(dateBirthRegister.text);
      if (dateValidationError != null) {
        setState(() => _dateError = dateValidationError);
        Alert.show(context, dateValidationError, type: TypeAlert.error);
        return;
      }
    }

    changeDisabledBtnRegister(true);
    final res = await authService.signUp(
      email: emailRegister.text,
      password: passwordRegister.text,
      gender: selectedValue,
      dateBirth: dateBirthRegister.text,
    );
    if (!mounted) return;
    if (res.type == TypeResponse.success &&
        res.response is Map &&
        res.response['token'] != null) {
      final saved = await Session.save(
        res.response['token'],
        res.response['name'] ?? '',
      );
      if (!mounted) return;
      if (saved) {
        appState.setUsername(res.response['name'] ?? '');
        appState.setIsLoggedIn(true);
        context.go('/');
      }
    } else {
      Alert.show(context, _extractError(res.response), type: TypeAlert.error);
    }
    changeDisabledBtnRegister(false);
  }

  void logIn() async {
    changeDisabledBtnLogin(true);
    if (email.text.isNotEmpty && password.text.isNotEmpty) {
      await authService.login(email.text, password.text).then((Response res) async {
        if (!mounted) return;
        if (res.type == TypeResponse.success) {
          Session.save(res.response['token'], res.response['name']).then((value) {
            if (!mounted) return;
            if (value) {
              appState.setUsername(res.response['name']);
              appState.setIsLoggedIn(true);
              context.go('/');
            } else {
              Alert.show(context, 'Ocorreu um erro!', type: TypeAlert.error);
            }
            changeDisabledBtnLogin(false);
          });
        } else {
          Alert.show(context, res.response.toString(), type: TypeAlert.error);
          changeDisabledBtnLogin(false);
        }
      }).catchError((_) {
        if (!mounted) return;
        Alert.show(context, 'Ocorreu um erro!', type: TypeAlert.error);
        changeDisabledBtnLogin(false);
      });
    } else {
      Alert.show(
        context,
        'Informe suas credenciais para prosseguir!',
        type: TypeAlert.error,
      );
      changeDisabledBtnLogin(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double bottomInset = MediaQuery.of(context).viewPadding.bottom;
    final bool isCompact = screenWidth < 600;
    final bool isNarrow = screenWidth < 430;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _overlayStyle,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/background-auth.png'),
              fit: BoxFit.cover,
            ),
          ),
          alignment: Alignment.center,
          child: SafeArea(
            top: true,
            bottom: true,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isCompact ? 16 : 24,
                isCompact ? 20 : 36,
                isCompact ? 16 : 24,
                24.0 + bottomInset,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(bottom: isCompact ? 22 : 32),
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () => context.go('/'),
                            child: Image.asset(
                              'assets/images/logo.png',
                              fit: BoxFit.contain,
                              width: isCompact ? 176 : 220,
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(isCompact ? 20 : 32),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.58),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.35),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildTabSwitcher(),
                            const SizedBox(height: 24),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              switchInCurve: Curves.easeOut,
                              switchOutCurve: Curves.easeIn,
                              child: _isRegisterTab
                                  ? KeyedSubtree(
                                      key: const ValueKey('register-tab'),
                                      child: _buildRegisterSection(
                                        isCompact: isCompact,
                                        isNarrow: isNarrow,
                                      ),
                                    )
                                  : KeyedSubtree(
                                      key: const ValueKey('login-tab'),
                                      child: _buildLoginSection(
                                        isCompact: isCompact,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabSwitcher() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.35),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _tabItem(
              label: 'Entrar',
              icon: Icons.login,
              selected: !_isRegisterTab,
              onTap: () => _switchTab(false),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _tabItem(
              label: 'Criar conta',
              icon: Icons.person_add_outlined,
              selected: _isRegisterTab,
              onTap: () => _switchTab(true),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabItem({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: selected
                ? Border.all(color: AppColors.yellowGold.withOpacity(0.75))
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? AppColors.yellowGold : Colors.white,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                softWrap: false,
                maxLines: 1,
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: selected ? AppColors.yellowGold : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoginSection({required bool isCompact}) {
    final double gap = isCompact ? 18 : 22;

    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Form(
        child: Column(
          children: [
            FocusTraversalOrder(
              order: const NumericFocusOrder(1),
              child: Input(
                focusNode: _loginEmailFocus,
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) => _loginPasswordFocus.requestFocus(),
                fillColor: Colors.white.withOpacity(0.55),
                controller: email,
                hintText: 'Informe seu email',
                fontColor: AppColors.whiteSmoke,
                type: TextInputType.emailAddress,
              ),
            ),
            SizedBox(height: gap),
            FocusTraversalOrder(
              order: const NumericFocusOrder(2),
              child: Input(
                focusNode: _loginPasswordFocus,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => logIn(),
                isObscure: togglePassword,
                fillColor: Colors.white.withOpacity(0.55),
                controller: password,
                hintText: 'Informe sua senha',
                fontColor: AppColors.whiteSmoke,
                type: TextInputType.visiblePassword,
                hasSuffix: true,
                onTapSuffixIcon: changeTogglePassword,
                suffixIconData: togglePassword ? MdiIcons.eyeOff : MdiIcons.eye,
              ),
            ),
            SizedBox(height: isCompact ? 14 : 18),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 8,
              spacing: 12,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FocusTraversalOrder(
                      order: const NumericFocusOrder(3),
                      child: Checkbox(
                        checkColor: Colors.white,
                        fillColor:
                            WidgetStateProperty.resolveWith(getColorCheckbox),
                        value: remember,
                        side: const BorderSide(color: Colors.transparent),
                        onChanged: (bool? value) {
                          setState(() => remember = value ?? false);
                        },
                      ),
                    ),
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        child: Text(
                          'Lembrar de mim.',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.white,
                          ),
                        ),
                        onTap: () => setState(() => remember = !remember),
                      ),
                    ),
                  ],
                ),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    child: Text(
                      'Esqueceu sua senha?',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white,
                        decoration: TextDecoration.underline,
                        decorationColor: Colors.white,
                      ),
                    ),
                    onTap: () => context.go('/auth/recuperar-senha'),
                  ),
                ),
              ],
            ),
            SizedBox(height: gap),
            FocusTraversalOrder(
              order: const NumericFocusOrder(4),
              child: Button(
                disabled: disabledBtn,
                onPressed: logIn,
                title: disabledBtn ? 'Conectando...' : 'Entrar',
              ),
            ),
            if (disabledBtn) ...[
              const SizedBox(height: 8),
              Text(
                'Na primeira carga, o servidor pode levar alguns segundos para despertar.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 11.5, color: Colors.white),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRegisterSection({
    required bool isCompact,
    required bool isNarrow,
  }) {
    final double gap = isCompact ? 18 : 20;

    final Widget genderWidget = FocusTraversalOrder(
      order: const NumericFocusOrder(3),
      child: Select(
        items: genders,
        selectedValue: selectedValue,
        hintText: 'Gênero',
        onChanged: onChangedSelect,
        fillColor: Colors.white.withOpacity(0.55),
        fontColor: AppColors.whiteSmoke,
      ),
    );

    final Widget dateWidget = FocusTraversalOrder(
      order: const NumericFocusOrder(4),
      child: Input(
        focusNode: _registerDateFocus,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => signUp(),
        fillColor: Colors.white.withOpacity(0.55),
        controller: dateBirthRegister,
        hintText: 'DD/MM/AAAA',
        fontColor: AppColors.whiteSmoke,
        type: TextInputType.number,
        maxLength: 10,
        inputFormatters: [_dateFormatter],
        fontSize: 13.5,
      ),
    );

    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Form(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FocusTraversalOrder(
              order: const NumericFocusOrder(1),
              child: Input(
                focusNode: _registerEmailFocus,
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) =>
                    _registerPasswordFocus.requestFocus(),
                fillColor: Colors.white.withOpacity(0.55),
                controller: emailRegister,
                hintText: 'Informe seu email',
                fontColor: AppColors.whiteSmoke,
                type: TextInputType.emailAddress,
              ),
            ),
            SizedBox(height: gap),
            FocusTraversalOrder(
              order: const NumericFocusOrder(2),
              child: Input(
                focusNode: _registerPasswordFocus,
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) => _registerDateFocus.requestFocus(),
                isObscure: togglePasswordRegister,
                fillColor: Colors.white.withOpacity(0.55),
                controller: passwordRegister,
                hintText: 'Informe uma senha',
                fontColor: AppColors.whiteSmoke,
                type: TextInputType.visiblePassword,
                hasSuffix: true,
                onTapSuffixIcon: changeTogglePasswordRegister,
                suffixIconData:
                    togglePasswordRegister ? MdiIcons.eyeOff : MdiIcons.eye,
              ),
            ),
            SizedBox(height: gap),
            if (isNarrow)
              Column(
                children: [
                  genderWidget,
                  const SizedBox(height: 14),
                  dateWidget,
                ],
              )
            else
              Row(
                children: [
                  Expanded(child: genderWidget),
                  const SizedBox(width: 14),
                  Expanded(child: dateWidget),
                ],
              ),
            if (_dateError != null) ...[
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.danger.withOpacity(0.88),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  _dateError!,
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
            SizedBox(height: gap),
            FocusTraversalOrder(
              order: const NumericFocusOrder(5),
              child: Button(
                disabled: disabledBtnRegister,
                onPressed: signUp,
                title: disabledBtnRegister ? 'Cadastrando...' : 'Cadastrar',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
