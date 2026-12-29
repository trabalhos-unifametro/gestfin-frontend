import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  final TextEditingController email = TextEditingController();
  final TextEditingController code = TextEditingController();
  final TextEditingController newPassword = TextEditingController();
  final TextEditingController confirmNewPassword = TextEditingController();
  bool toggleNewPassword = true;
  bool toggleConfirmNewPassword = true;
  int indexTab = 0;

  static const SystemUiOverlayStyle _overlayStyle = SystemUiOverlayStyle(
    statusBarColor: AppColors.primary,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: AppColors.primary,
    systemNavigationBarIconBrightness: Brightness.light,
    systemNavigationBarDividerColor: Colors.transparent,
  );

  @override
  void dispose() {
    email.dispose();
    code.dispose();
    newPassword.dispose();
    confirmNewPassword.dispose();
    super.dispose();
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

  void nextStep() {
    setState(() {
      switch (indexTab) {
        case 0:
          indexTab = 1;
          break;
        case 1:
          indexTab = 2;
          break;
        case 2:
          indexTab = 0;
          break;
      }
    });
  }

  void changeTogglePassword() {
    setState(() => toggleNewPassword = !toggleNewPassword);
  }

  void changeToggleConfirmPassword() {
    setState(() => toggleConfirmNewPassword = !toggleConfirmNewPassword);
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
          const SizedBox(height: 20),
          Text(
            'Informe seu email abaixo e enviaremos um código de verificação para recuperar sua senha.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: isMobile ? 14 : 15),
          ),
          const SizedBox(height: 24),
          Form(
            child: Column(
              children: [
                Input(
                  fillColor: Colors.white.withOpacity(0.5),
                  controller: email,
                  hintText: 'Informe seu email',
                  fontColor: AppColors.whiteSmoke,
                  type: TextInputType.emailAddress,
                ),
                const SizedBox(height: 28),
                Button(title: 'Próximo', onPressed: nextStep),
              ],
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
          const SizedBox(height: 20),
          Text(
            'Informe abaixo o código de verificação que enviamos ao seu email. Confira na caixa de entrada e spam.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: isMobile ? 14 : 15),
          ),
          const SizedBox(height: 24),
          Form(
            child: Column(
              children: [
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
                Button(title: 'Próximo', onPressed: nextStep),
              ],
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
          const SizedBox(height: 20),
          Text(
            'Informe abaixo sua nova senha e confirme ela antes de salvar.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: isMobile ? 14 : 15),
          ),
          const SizedBox(height: 24),
          Form(
            child: Column(
              children: [
                Input(
                  isObscure: toggleNewPassword,
                  fillColor: Colors.white.withOpacity(0.5),
                  controller: newPassword,
                  hintText: 'Nova senha',
                  fontColor: AppColors.whiteSmoke,
                  type: TextInputType.visiblePassword,
                  hasSuffix: true,
                  onTapSuffixIcon: changeTogglePassword,
                  suffixIconData: toggleNewPassword ? MdiIcons.eyeOff : MdiIcons.eye,
                ),
                const SizedBox(height: 20),
                Input(
                  isObscure: toggleConfirmNewPassword,
                  fillColor: Colors.white.withOpacity(0.5),
                  controller: confirmNewPassword,
                  hintText: 'Confirme sua nova senha',
                  fontColor: AppColors.whiteSmoke,
                  type: TextInputType.visiblePassword,
                  hasSuffix: true,
                  onTapSuffixIcon: changeToggleConfirmPassword,
                  suffixIconData: toggleConfirmNewPassword ? MdiIcons.eyeOff : MdiIcons.eye,
                ),
                const SizedBox(height: 24),
                Button(title: 'Salvar', onPressed: nextStep),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
