import 'package:flutter/material.dart';
import 'package:gestfin_frontend/services/config.dart';
import 'package:gestfin_frontend/services/user_service.dart';
import 'package:gestfin_frontend/utils/alerts.dart';
import 'package:gestfin_frontend/utils/app_colors.dart';
import 'package:gestfin_frontend/widgets/base/BaseLayout.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import '../../widgets/components/button.dart';
import '../../widgets/components/input.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final TextEditingController currentPassword = TextEditingController();
  final TextEditingController newPassword = TextEditingController();
  final TextEditingController confirmNewPassword = TextEditingController();
  bool toggleCurrentPassword = true;
  bool toggleNewPassword = true;
  bool toggleConfirmNewPassword = true;
  bool _saving = false;

  @override
  void dispose() {
    currentPassword.dispose();
    newPassword.dispose();
    confirmNewPassword.dispose();
    super.dispose();
  }

  Future<void> _savePassword() async {
    if (currentPassword.text.isEmpty ||
        newPassword.text.isEmpty ||
        confirmNewPassword.text.isEmpty) {
      Alert.show(context, 'Preencha todos os campos de senha.', type: TypeAlert.error);
      return;
    }
    if (newPassword.text != confirmNewPassword.text) {
      Alert.show(context, 'A confirmação da nova senha não confere.', type: TypeAlert.error);
      return;
    }

    setState(() => _saving = true);
    final res = await UserService().changePassword(
      currentPassword: currentPassword.text,
      newPassword: newPassword.text,
      confirmNewPassword: confirmNewPassword.text,
    );
    if (!mounted) return;
    setState(() => _saving = false);

    if (res.type == TypeResponse.success) {
      currentPassword.clear();
      newPassword.clear();
      confirmNewPassword.clear();
      Alert.show(context, 'Nova senha salva com sucesso!', type: TypeAlert.success);
    } else {
      final msg = res.response is String
          ? res.response
          : (res.response is Map && res.response['error'] != null
              ? res.response['error'].toString()
              : 'Não foi possível atualizar a senha.');
      Alert.show(context, msg, type: TypeAlert.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 600;

    return BaseLayout(
      title: "Mudar senha",
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 30, vertical: 24),
            width: double.infinity,
            constraints: BoxConstraints(
              minHeight: isMobile ? 180 : 280,
            ),
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/banner-homepage.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Redefinir senha',
                  style: GoogleFonts.poppins(
                    fontSize: isMobile ? 22 : 25,
                    color: AppColors.whiteSmoke,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(isMobile ? 16 : 24, 24, isMobile ? 16 : 24, 24),
            width: double.infinity,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                  constraints: const BoxConstraints(maxWidth: 550),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Form(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Input(
                          isObscure: toggleCurrentPassword,
                          controller: currentPassword,
                          hintText: 'Digite sua senha atual',
                          type: TextInputType.visiblePassword,
                          hasSuffix: true,
                          suffixWithBorder: true,
                          onTapSuffixIcon: () => setState(() => toggleCurrentPassword = !toggleCurrentPassword),
                          suffixIconData: toggleCurrentPassword ? MdiIcons.eyeOff : MdiIcons.eye,
                        ),
                        const SizedBox(height: 20),
                        Input(
                          isObscure: toggleNewPassword,
                          controller: newPassword,
                          hintText: 'Digite sua nova senha',
                          type: TextInputType.visiblePassword,
                          hasSuffix: true,
                          suffixWithBorder: true,
                          onTapSuffixIcon: () => setState(() => toggleNewPassword = !toggleNewPassword),
                          suffixIconData: toggleNewPassword ? MdiIcons.eyeOff : MdiIcons.eye,
                        ),
                        const SizedBox(height: 20),
                        Input(
                          isObscure: toggleConfirmNewPassword,
                          controller: confirmNewPassword,
                          hintText: 'Confirme sua nova senha',
                          type: TextInputType.visiblePassword,
                          hasSuffix: true,
                          suffixWithBorder: true,
                          onTapSuffixIcon: () => setState(() => toggleConfirmNewPassword = !toggleConfirmNewPassword),
                          suffixIconData: toggleConfirmNewPassword ? MdiIcons.eyeOff : MdiIcons.eye,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Requisitos: mínimo 8 caracteres, 1 maiúscula, 1 minúscula, 1 número e 1 caractere especial.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.black54),
                        ),
                        const SizedBox(height: 20),
                        Button(
                          disabled: _saving,
                          onPressed: _savePassword,
                          title: _saving ? 'Salvando...' : 'Salvar nova senha',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
