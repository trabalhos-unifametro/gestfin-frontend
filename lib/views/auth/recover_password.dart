import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestfin_frontend/services/authentication_service.dart';
import 'package:gestfin_frontend/services/config.dart';
import 'package:gestfin_frontend/utils/alerts.dart';
import 'package:gestfin_frontend/utils/app_colors.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';

import '../../widgets/components/button.dart';
import '../../widgets/components/input.dart';

class RecoverPasswordPage extends StatefulWidget {
  const RecoverPasswordPage({super.key});

  @override
  State<RecoverPasswordPage> createState() => _RecoverPasswordPageState();
}

class _RecoverPasswordPageState extends State<RecoverPasswordPage> {
  final AuthenticationService _authService = AuthenticationService();
  final TextEditingController email = TextEditingController();
  final TextEditingController code = TextEditingController();
  final TextEditingController newPassword = TextEditingController();
  final TextEditingController confirmNewPassword = TextEditingController();
  bool toggleNewPassword = true;
  bool toggleConfirmNewPassword = true;
  bool _loading = false;
  int indexTab = 0;

  static const SystemUiOverlayStyle _overlayStyle = SystemUiOverlayStyle(
    statusBarColor: AppColors.primary,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: AppColors.primary,
    systemNavigationBarIconBrightness: Brightness.light,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarContrastEnforced: false,
  );

  @override
  void dispose() {
    email.dispose();
    code.dispose();
    newPassword.dispose();
    confirmNewPassword.dispose();
    super.dispose();
  }

  String _extractMsg(dynamic data, String fallback) {
    if (data is String && data.trim().isNotEmpty) return data;
    if (data is Map && data['error'] != null) return data['error'].toString();
    return fallback;
  }

  Future<void> _submitStepZero() async {
    if (email.text.trim().isEmpty || !email.text.contains('@')) {
      Alert.show(context, 'Informe um e-mail válido.', type: TypeAlert.error);
      return;
    }
    setState(() => _loading = true);
    final res = await _authService.generateRecoverCode(email.text);
    if (!mounted) return;
    setState(() => _loading = false);

    if (res.type == TypeResponse.success) {
      Alert.show(context, _extractMsg(res.response, 'Código enviado ao seu e-mail!'), type: TypeAlert.success);
      setState(() => indexTab = 1);
    } else {
      Alert.show(context, _extractMsg(res.response, 'Não foi possível enviar o código.'), type: TypeAlert.error);
    }
  }

  Future<void> _submitStepOne() async {
    if (code.text.trim().length != 5) {
      Alert.show(context, 'Informe o código de 5 dígitos enviado ao seu e-mail.', type: TypeAlert.error);
      return;
    }
    setState(() => _loading = true);
    final res = await _authService.confirmRecoverCode(email.text, code.text);
    if (!mounted) return;
    setState(() => _loading = false);

    if (res.type == TypeResponse.success) {
      setState(() => indexTab = 2);
    } else {
      Alert.show(context, _extractMsg(res.response, 'Código inválido ou expirado.'), type: TypeAlert.error);
    }
  }

  Future<void> _submitStepTwo() async {
    if (newPassword.text.isEmpty || confirmNewPassword.text.isEmpty) {
      Alert.show(context, 'Preencha e confirme a nova senha.', type: TypeAlert.error);
      return;
    }
    if (newPassword.text != confirmNewPassword.text) {
      Alert.show(context, 'As senhas não coincidem.', type: TypeAlert.error);
      return;
    }
    setState(() => _loading = true);
    final res = await _authService.recoverPassword(
      email: email.text,
      code: code.text,
      newPassword: newPassword.text,
      confirmNewPassword: confirmNewPassword.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);

    if (res.type == TypeResponse.success) {
      Alert.show(context, _extractMsg(res.response, 'Senha redefinida com sucesso!'), type: TypeAlert.success);
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) context.go('/auth/login');
      });
    } else {
      Alert.show(context, _extractMsg(res.response, 'Não foi possível redefinir a senha.'), type: TypeAlert.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double bottomInset = MediaQuery.of(context).viewPadding.bottom;
    final bool isMobile = screenWidth < 600;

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
                isMobile ? 16 : 24,
                isMobile ? 24 : 40,
                isMobile ? 16 : 24,
                24.0 + bottomInset,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.only(bottom: isMobile ? 28 : 48),
                    alignment: Alignment.center,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        child: Image.asset(
                          'assets/images/logo.png',
                          fit: BoxFit.contain,
                          width: isMobile ? 170 : 220,
                        ),
                        onTap: () => context.go('/'),
                      ),
                    ),
                  ),
                  if (indexTab == 0)
                    stepZero(isMobile)
                  else if (indexTab == 1)
                    stepOne(isMobile)
                  else if (indexTab == 2)
                    stepTwo(isMobile),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget stepZero(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: isMobile ? 24 : 30,
        horizontal: isMobile ? 20 : 40,
      ),
      constraints: const BoxConstraints(maxWidth: 450),
      decoration: BoxDecoration(
        color: Colors.white60,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            'Recuperação de senha',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 18),
          Text(
            'Informe seu email abaixo e enviaremos um código de verificação para recuperar sua senha.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: isMobile ? 14 : 15),
          ),
          const SizedBox(height: 24),
          Input(
            fillColor: Colors.white.withOpacity(0.5),
            controller: email,
            hintText: 'Informe seu email',
            fontColor: AppColors.whiteSmoke,
            type: TextInputType.emailAddress,
          ),
          const SizedBox(height: 28),
          Button(
            disabled: _loading,
            title: _loading ? 'Enviando...' : 'Próximo',
            onPressed: _submitStepZero,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: _loading ? null : () => context.go('/auth/login'),
            child: Text(
              'Voltar para o login',
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget stepOne(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: isMobile ? 24 : 30,
        horizontal: isMobile ? 20 : 40,
      ),
      constraints: const BoxConstraints(maxWidth: 450),
      decoration: BoxDecoration(
        color: Colors.white60,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            'Verificação do código',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 18),
          Text(
            'Informe abaixo o código de verificação de 5 dígitos que enviamos ao seu email. Confira na caixa de entrada e spam.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: isMobile ? 14 : 15),
          ),
          const SizedBox(height: 24),
          Input(
            textAlign: TextAlign.center,
            fillColor: Colors.white.withOpacity(0.5),
            controller: code,
            hintText: '_ _ _ _ _',
            fontColor: AppColors.whiteSmoke,
            type: TextInputType.text,
            fontSize: 18,
            textLetterSpacing: isMobile ? 10 : 18,
            textHintLetterSpacing: isMobile ? 10 : 18,
            maxLength: 5,
          ),
          const SizedBox(height: 28),
          Button(
            disabled: _loading,
            title: _loading ? 'Validando...' : 'Próximo',
            onPressed: _submitStepOne,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: _loading ? null : () => setState(() => indexTab = 0),
            child: Text(
              'Reenviar código / trocar e-mail',
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget stepTwo(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: isMobile ? 24 : 30,
        horizontal: isMobile ? 20 : 40,
      ),
      constraints: const BoxConstraints(maxWidth: 450),
      decoration: BoxDecoration(
        color: Colors.white60,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            'Redefinir senha',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 18),
          Text(
            'Informe abaixo sua nova senha (mín. 8 caracteres, maiúscula, minúscula, número e símbolo) e confirme antes de salvar.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: isMobile ? 13 : 14),
          ),
          const SizedBox(height: 24),
          Input(
            isObscure: toggleNewPassword,
            fillColor: Colors.white.withOpacity(0.5),
            controller: newPassword,
            hintText: 'Nova senha',
            fontColor: AppColors.whiteSmoke,
            type: TextInputType.visiblePassword,
            hasSuffix: true,
            onTapSuffixIcon: () => setState(() => toggleNewPassword = !toggleNewPassword),
            suffixIconData: toggleNewPassword ? MdiIcons.eyeOff : MdiIcons.eye,
          ),
          const SizedBox(height: 18),
          Input(
            isObscure: toggleConfirmNewPassword,
            fillColor: Colors.white.withOpacity(0.5),
            controller: confirmNewPassword,
            hintText: 'Confirme sua nova senha',
            fontColor: AppColors.whiteSmoke,
            type: TextInputType.visiblePassword,
            hasSuffix: true,
            onTapSuffixIcon: () => setState(() => toggleConfirmNewPassword = !toggleConfirmNewPassword),
            suffixIconData: toggleConfirmNewPassword ? MdiIcons.eyeOff : MdiIcons.eye,
          ),
          const SizedBox(height: 24),
          Button(
            disabled: _loading,
            title: _loading ? 'Salvando...' : 'Salvar',
            onPressed: _submitStepTwo,
          ),
        ],
      ),
    );
  }
}
