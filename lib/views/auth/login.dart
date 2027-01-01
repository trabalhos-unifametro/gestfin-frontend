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

    // Conta quantos dígitos havia antes do cursor para manter posição natural ao editar/apagar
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
    super.initState();
  }

  @override
  void dispose() {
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

  void changeTogglePassword() {
    setState(() => togglePassword = !togglePassword);
  }

  void changeTogglePasswordRegister() {
    setState(() => togglePasswordRegister = !togglePasswordRegister);
  }

  Color getColorCheckbox(Set<MaterialState> states) {
    const Set<MaterialState> interactiveStates = <MaterialState>{
      MaterialState.pressed,
      MaterialState.hovered,
      MaterialState.focused,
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
        "Informe e-mail e senha para cadastrar!",
        type: TypeAlert.error,
      );
      return;
    }
    if (dateBirthRegister.text.isNotEmpty &&
        dateBirthRegister.text.length < 10) {
      Alert.show(
        context,
        "Informe a data de nascimento completa (DD/MM/AAAA).",
        type: TypeAlert.error,
      );
      return;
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
              Alert.show(context, "Ocorreu um erro!", type: TypeAlert.error);
            }
            changeDisabledBtnLogin(false);
          });
        } else {
          Alert.show(context, res.response.toString(), type: TypeAlert.error);
          changeDisabledBtnLogin(false);
        }
      }).catchError((_) {
        if (!mounted) return;
        Alert.show(context, "Ocorreu um erro!", type: TypeAlert.error);
        changeDisabledBtnLogin(false);
      });
    } else {
      Alert.show(
        context,
        "Informe suas credenciais para prosseguir!",
        type: TypeAlert.error,
      );
      changeDisabledBtnLogin(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double bottomInset = MediaQuery.of(context).viewPadding.bottom;
    final bool isCompact = screenWidth < 780;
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
                isCompact ? 20 : 40,
                isCompact ? 16 : 24,
                24.0 + bottomInset,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.only(bottom: isCompact ? 24 : 40),
                    alignment: Alignment.center,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        child: Image.asset(
                          'assets/images/logo.png',
                          fit: BoxFit.contain,
                          width: isCompact ? 170 : 220,
                        ),
                        onTap: () => context.go('/'),
                      ),
                    ),
                  ),
                  Container(
                    constraints: BoxConstraints(
                      maxWidth: isCompact ? 500 : 900,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white60,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: isCompact
                        ? Column(
                            children: [
                              _buildLoginSection(isCompact: true),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                child: Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: Colors.white.withOpacity(0.5),
                                ),
                              ),
                              _buildRegisterSection(
                                isCompact: true,
                                isNarrow: isNarrow,
                              ),
                            ],
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: _buildLoginSection(isCompact: false),
                              ),
                              Container(
                                height: 380,
                                width: 1,
                                color: Colors.white.withOpacity(0.5),
                              ),
                              Expanded(
                                child: _buildRegisterSection(
                                  isCompact: false,
                                  isNarrow: false,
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
    );
  }

  Widget _buildLoginSection({required bool isCompact}) {
    final double pad = isCompact ? 20 : 44;
    final double gap = isCompact ? 20 : 32;

    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Padding(
        padding: EdgeInsets.all(pad),
        child: Form(
          child: Column(
            children: [
              Text(
                'Entre',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: gap),
              FocusTraversalOrder(
                order: const NumericFocusOrder(1),
                child: Input(
                  focusNode: _loginEmailFocus,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) => _loginPasswordFocus.requestFocus(),
                  fillColor: Colors.white.withOpacity(0.5),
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
                  fillColor: Colors.white.withOpacity(0.5),
                  controller: password,
                  hintText: 'Informe sua senha',
                  fontColor: AppColors.whiteSmoke,
                  type: TextInputType.visiblePassword,
                  hasSuffix: true,
                  onTapSuffixIcon: changeTogglePassword,
                  suffixIconData: togglePassword ? MdiIcons.eyeOff : MdiIcons.eye,
                ),
              ),
              SizedBox(height: isCompact ? 16 : 28),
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
                              MaterialStateProperty.resolveWith(getColorCheckbox),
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
      ),
    );
  }

  Widget _buildRegisterSection({
    required bool isCompact,
    required bool isNarrow,
  }) {
    final double pad = isCompact ? 20 : 44;
    final double gap = isCompact ? 20 : 28;

    final Widget genderWidget = FocusTraversalOrder(
      order: const NumericFocusOrder(3),
      child: Select(
        items: genders,
        selectedValue: selectedValue,
        hintText: 'Gênero',
        onChanged: onChangedSelect,
        fillColor: Colors.white.withOpacity(0.5),
        fontColor: AppColors.whiteSmoke,
      ),
    );

    final Widget dateWidget = FocusTraversalOrder(
      order: const NumericFocusOrder(4),
      child: Input(
        focusNode: _registerDateFocus,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => signUp(),
        fillColor: Colors.white.withOpacity(0.5),
        controller: dateBirthRegister,
        hintText: 'DD/MM/AAAA',
        fontColor: AppColors.whiteSmoke,
        type: TextInputType.number,
        maxLength: 10,
        inputFormatters: [_dateFormatter],
        fontSize: 13,
      ),
    );

    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Padding(
        padding: EdgeInsets.all(pad),
        child: Form(
          child: Column(
            children: [
              Text(
                'Cadastre-se',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: gap),
              FocusTraversalOrder(
                order: const NumericFocusOrder(1),
                child: Input(
                  focusNode: _registerEmailFocus,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) =>
                      _registerPasswordFocus.requestFocus(),
                  fillColor: Colors.white.withOpacity(0.5),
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
                  fillColor: Colors.white.withOpacity(0.5),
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
                    const SizedBox(height: 16),
                    dateWidget,
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(child: genderWidget),
                    const SizedBox(width: 16),
                    Expanded(child: dateWidget),
                  ],
                ),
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
      ),
    );
  }
}
