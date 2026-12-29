import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestfin_frontend/utils/app_colors.dart';
import 'package:gestfin_frontend/widgets/base/Footer.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/index.dart';
import '../../services/session.dart';
import '../../utils/alerts.dart';

class BaseLayout extends StatefulWidget {
  final Widget body;
  final String title;
  const BaseLayout({super.key, required this.body, required this.title});

  @override
  State<BaseLayout> createState() => _BaseLayoutState();
}

class _BaseLayoutState extends State<BaseLayout> {
  final List<String> items = [
    'Meus dados',
    'Redefinir senha',
    'Sair',
  ];
  final List<int> indexes = [0, 1, 2];

  static const SystemUiOverlayStyle _overlayStyle = SystemUiOverlayStyle(
    statusBarColor: AppColors.primary,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: AppColors.primary,
    systemNavigationBarIconBrightness: Brightness.light,
    systemNavigationBarDividerColor: Colors.transparent,
  );

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;
    final double heightTopBar = isMobile ? 76 : 96;
    final double logoWidth = isMobile ? 132 : 200;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _overlayStyle,
      child: Title(
        title: "GestFin - ${widget.title}",
        color: AppColors.yellowGold,
        child: Scaffold(
          backgroundColor: AppColors.whiteSmoke,
          appBar: AppBar(
            systemOverlayStyle: _overlayStyle,
            automaticallyImplyLeading: false,
            scrolledUnderElevation: 0,
            toolbarHeight: heightTopBar,
            backgroundColor: AppColors.primary,
            titleSpacing: 0,
            title: Container(
              color: AppColors.primary,
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 30),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      child: Image.asset(
                        'assets/images/logo.png',
                        fit: BoxFit.contain,
                        width: logoWidth,
                      ),
                      onTap: () {
                        context.go('/');
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: appState.isLoggedIn
                        ? menuOptions(appState, isMobile)
                        : signInOrRegister(isMobile),
                  ),
                ],
              ),
            ),
          ),
          body: SafeArea(
            top: false,
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: double.infinity,
                          color: AppColors.whiteSmoke,
                          child: widget.body,
                        ),
                        const Footer(),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void selectMenuOptions(int? i, AppState appState) {
    switch (i) {
      case 0:
        context.go('/meus-dados');
        break;
      case 1:
        context.go('/redefinir-senha');
        break;
      case 2:
        Session.destroy().then((value) {
          if (!mounted) return;
          if (value) {
            appState.setIsLoggedIn(false);
            context.go('/auth/login');
          } else {
            Alert.show(context, 'Ocorreu um erro ao tentar encerrar essa sessão.', type: TypeAlert.error);
          }
        }).catchError((_) {
          if (!mounted) return;
          Alert.show(context, 'Ocorreu algum erro ao tentar encerrar essa sessão.', type: TypeAlert.error);
        });
        break;
      default:
        break;
    }
  }

  Widget signInOrRegister(bool isMobile) {
    final double fontSize = isMobile ? 13 : 15;
    if (isMobile) {
      return Wrap(
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 6,
        runSpacing: 2,
        children: [
          GestureDetector(
            onTap: () => context.go('/auth/login'),
            child: Text(
              'Entre',
              style: GoogleFonts.poppins(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.yellowGold,
                color: AppColors.whiteSmoke,
              ),
            ),
          ),
          Text('ou', style: GoogleFonts.poppins(fontSize: fontSize - 1, color: AppColors.whiteSmoke)),
          GestureDetector(
            onTap: () => context.go('/auth/login'),
            child: Text(
              'Cadastre-se',
              style: GoogleFonts.poppins(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.yellowGold,
                color: AppColors.whiteSmoke,
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            child: Text(
              'Entre',
              style: GoogleFonts.poppins(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                shadows: [const Shadow(color: AppColors.whiteSmoke, offset: Offset(0, -3))],
                decorationColor: AppColors.whiteSmoke,
                decoration: TextDecoration.underline,
                decorationThickness: 2,
                color: Colors.transparent,
              ),
            ),
            onTap: () => context.go('/auth/login'),
          ),
        ),
        Text('ou', style: GoogleFonts.poppins(fontSize: fontSize, color: AppColors.whiteSmoke)),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            child: Text(
              'Cadastre-se',
              style: GoogleFonts.poppins(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                shadows: [const Shadow(color: AppColors.whiteSmoke, offset: Offset(0, -3))],
                decorationColor: AppColors.whiteSmoke,
                decoration: TextDecoration.underline,
                decorationThickness: 2,
                color: Colors.transparent,
              ),
            ),
            onTap: () => context.go('/auth/login'),
          ),
        ),
      ],
    );
  }

  Widget menuOptions(AppState appState, bool isMobile) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (!isMobile)
          Text(
            'Bem-vindo de volta,',
            style: GoogleFonts.poppins(fontSize: 14, color: AppColors.whiteSmoke),
          ),
        DropdownButtonHideUnderline(
          child: DropdownButton2<int>(
            alignment: Alignment.centerRight,
            isExpanded: true,
            hint: Text(
              appState.username.isNotEmpty ? appState.username : 'Minha conta',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: GoogleFonts.poppins(
                fontSize: isMobile ? 13 : 15,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.yellowGold,
                color: AppColors.whiteSmoke,
              ),
            ),
            items: indexes
                .map(
                  (int i) => DropdownMenuItem<int>(
                    alignment: Alignment.center,
                    value: i,
                    child: Text(
                      items[i],
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(fontSize: 14),
                    ),
                  ),
                )
                .toList(),
            onChanged: (int? i) => selectMenuOptions(i, appState),
            buttonStyleData: ButtonStyleData(
              padding: EdgeInsets.zero,
              height: 40,
              width: isMobile ? 145 : 180,
            ),
            menuItemStyleData: const MenuItemStyleData(
              height: 40,
            ),
          ),
        ),
      ],
    );
  }
}
