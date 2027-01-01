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
  final bool isLoading;
  final String loadingText;

  const BaseLayout({
    super.key,
    required this.body,
    required this.title,
    this.isLoading = false,
    this.loadingText = 'Carregando dados...',
  });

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
    systemNavigationBarContrastEnforced: false,
  );

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;
    final double heightTopBar = isMobile ? 76 : 96;
    final double logoWidth = isMobile ? 116 : 190;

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
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 28),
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
                      onTap: () => context.go('/'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _syncStatusBadge(appState.syncStatus, isMobile),
                        SizedBox(width: isMobile ? 8 : 16),
                        Flexible(
                          child: appState.isLoggedIn
                              ? menuOptions(appState, isMobile)
                              : signInOrRegister(isMobile),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          body: Stack(
            children: [
              SafeArea(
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
              if (widget.isLoading) _buildLoadingOverlay(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _syncStatusBadge(SyncStatus status, bool isMobile) {
    final Color bg;
    final Color border;
    final Color dot;
    final Color text;
    final String label;
    final String tooltip;

    switch (status) {
      case SyncStatus.updating:
        bg = const Color(0xFF1E3A8A).withOpacity(0.45);
        border = const Color(0xFF60A5FA).withOpacity(0.7);
        dot = const Color(0xFF60A5FA);
        text = const Color(0xFFDBEAFE);
        label = 'Atualizando';
        tooltip = 'Buscando dados atualizados da API...';
        break;
      case SyncStatus.cached:
        bg = const Color(0xFF78350F).withOpacity(0.45);
        border = const Color(0xFFFBBF24).withOpacity(0.75);
        dot = const Color(0xFFFBBF24);
        text = const Color(0xFFFEF3C7);
        label = 'Cache';
        tooltip = 'Não foi possível atualizar agora. Exibindo últimos dados salvos em cache.';
        break;
      case SyncStatus.updated:
        bg = const Color(0xFF064E3B).withOpacity(0.45);
        border = const Color(0xFF34D399).withOpacity(0.7);
        dot = const Color(0xFF34D399);
        text = const Color(0xFFD1FAE5);
        label = 'Atualizado';
        tooltip = 'Dados carregados com sucesso da API.';
        break;
    }

    return Tooltip(
      message: tooltip,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 8 : 11,
          vertical: isMobile ? 4 : 5,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: dot,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: isMobile ? 10.5 : 12,
                fontWeight: FontWeight.w600,
                color: text,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Positioned.fill(
      child: Container(
        color: AppColors.primary.withOpacity(0.68),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 380),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.yellowGold, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 44,
                height: 44,
                child: CircularProgressIndicator(
                  strokeWidth: 3.5,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.yellowGold),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                widget.loadingText,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.yellowGold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Conectando ao servidor da GestFin. Na primeira carga, pode levar alguns segundos para despertar.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: AppColors.whiteSmoke.withOpacity(0.85),
                ),
              ),
            ],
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
    final double fontSize = isMobile ? 12 : 15;
    if (isMobile) {
      return Wrap(
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 5,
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
                decorationColor: AppColors.yellowGold,
                decoration: TextDecoration.underline,
                decorationThickness: 2,
                color: AppColors.whiteSmoke,
              ),
            ),
            onTap: () => context.go('/auth/login'),
          ),
        ),
        Text('ou', style: GoogleFonts.poppins(fontSize: fontSize - 1, color: AppColors.whiteSmoke)),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            child: Text(
              'Cadastre-se',
              style: GoogleFonts.poppins(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                decorationColor: AppColors.yellowGold,
                decoration: TextDecoration.underline,
                decorationThickness: 2,
                color: AppColors.whiteSmoke,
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
            style: GoogleFonts.poppins(fontSize: 13, color: AppColors.whiteSmoke),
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
                fontSize: isMobile ? 12.5 : 15,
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
              height: 36,
              width: isMobile ? 118 : 170,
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
