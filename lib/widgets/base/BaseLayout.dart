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
    final bool isVeryNarrow = screenWidth < 460;
    final double heightTopBar = isMobile ? 68 : 92;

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
            elevation: 0,
            toolbarHeight: heightTopBar,
            backgroundColor: AppColors.primary,
            surfaceTintColor: AppColors.primary,
            titleSpacing: 0,
            title: Container(
              height: heightTopBar,
              width: double.infinity,
              color: AppColors.primary,
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 28),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildBrand(isMobile: isMobile, isVeryNarrow: isVeryNarrow),
                  SizedBox(width: isMobile ? 10 : 16),
                  Flexible(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _syncStatusBadge(appState.syncStatus, isMobile),
                            SizedBox(width: isMobile ? 8 : 16),
                            appState.isLoggedIn
                                ? menuOptions(
                                    appState,
                                    isMobile: isMobile,
                                    isVeryNarrow: isVeryNarrow,
                                  )
                                : signInOrRegister(
                                    isMobile: isMobile,
                                    isVeryNarrow: isVeryNarrow,
                                  ),
                          ],
                        ),
                      ),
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

  Widget _buildBrand({required bool isMobile, required bool isVeryNarrow}) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => context.go('/'),
        behavior: HitTestBehavior.opaque,
        child: isMobile
            ? Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'assets/images/logo-icone-app.png',
                      width: isVeryNarrow ? 32 : 36,
                      height: isVeryNarrow ? 32 : 36,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'GESTFIN',
                    softWrap: false,
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    style: GoogleFonts.poppins(
                      fontSize: isVeryNarrow ? 15 : 16.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                      color: AppColors.yellowGold,
                    ),
                  ),
                ],
              )
            : Image.asset(
                'assets/images/logo.png',
                fit: BoxFit.contain,
                width: 190,
                height: 46,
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
              softWrap: false,
              maxLines: 1,
              overflow: TextOverflow.fade,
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

  Widget signInOrRegister({required bool isMobile, required bool isVeryNarrow}) {
    if (isMobile) {
      if (isVeryNarrow) {
        return MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => context.go('/auth/login'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: AppColors.yellowGold.withOpacity(0.85),
                  width: 1,
                ),
                color: AppColors.yellowGold.withOpacity(0.12),
              ),
              child: Text(
                'Entrar',
                softWrap: false,
                maxLines: 1,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.whiteSmoke,
                ),
              ),
            ),
          ),
        );
      }

      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => context.go('/auth/login'),
            child: Text(
              'Entre',
              softWrap: false,
              maxLines: 1,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.yellowGold,
                color: AppColors.whiteSmoke,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Text(
              'ou',
              softWrap: false,
              maxLines: 1,
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                color: AppColors.whiteSmoke.withOpacity(0.85),
              ),
            ),
          ),
          GestureDetector(
            onTap: () => context.go('/auth/login'),
            child: Text(
              'Cadastre-se',
              softWrap: false,
              maxLines: 1,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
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

    const double fontSize = 15;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => context.go('/auth/login'),
            child: Text(
              'Entre',
              softWrap: false,
              maxLines: 1,
              style: GoogleFonts.poppins(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                decorationColor: AppColors.yellowGold,
                decoration: TextDecoration.underline,
                decorationThickness: 2,
                color: AppColors.whiteSmoke,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            'ou',
            softWrap: false,
            maxLines: 1,
            style: GoogleFonts.poppins(
              fontSize: fontSize - 1,
              color: AppColors.whiteSmoke.withOpacity(0.85),
            ),
          ),
        ),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => context.go('/auth/login'),
            child: Text(
              'Cadastre-se',
              softWrap: false,
              maxLines: 1,
              style: GoogleFonts.poppins(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                decorationColor: AppColors.yellowGold,
                decoration: TextDecoration.underline,
                decorationThickness: 2,
                color: AppColors.whiteSmoke,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget menuOptions(
    AppState appState, {
    required bool isMobile,
    required bool isVeryNarrow,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!isMobile)
          Text(
            'Bem-vindo de volta,',
            softWrap: false,
            maxLines: 1,
            style: GoogleFonts.poppins(fontSize: 12.5, color: AppColors.whiteSmoke),
          ),
        DropdownButtonHideUnderline(
          child: DropdownButton2<int>(
            alignment: Alignment.centerRight,
            isExpanded: true,
            hint: Text(
              appState.username.isNotEmpty ? appState.username : 'Minha conta',
              softWrap: false,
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
              height: 34,
              width: isVeryNarrow ? 96 : (isMobile ? 116 : 170),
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
