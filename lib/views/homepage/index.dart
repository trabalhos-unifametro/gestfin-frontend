import 'package:flutter/material.dart';
import 'package:gestfin_frontend/utils/app_colors.dart';
import 'package:gestfin_frontend/widgets/base/BaseLayout.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool hoverBtn1 = false;
  bool hoverBtn2 = false;

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;
    final bool isTablet = screenWidth >= 600 && screenWidth < 960;

    final List<Map<String, String>> serviceCards = [
      {
        'title': 'Organizar despesas',
        'subtitle': 'Aqui você irá definir suas despesas do mês, e terá uma visão e dicas de como se organizar melhor.',
        'image': 'assets/images/bkg-card-service-1.png',
        'route': '/organizar-despesas',
      },
      {
        'title': 'Meus objetivos',
        'subtitle': 'Aqui você irá definir seus objetivos financeiros, e de acordo com seu perfil, vamos calcular o melhor caminho para alcançá-lo.',
        'image': 'assets/images/bkg-card-service-2.png',
        'route': '/meus-objetivos',
      },
      {
        'title': 'Sugestões de investimento',
        'subtitle': 'Aqui vamos nos basear no seu perfil para encontrarmos os melhores investimentos de acordo com o seu gosto.',
        'image': 'assets/images/bkg-card-service-3.png',
        'route': '/investimentos',
      },
      {
        'title': '50%, 30% e 20%',
        'subtitle': 'Conheça aqui o método 50, 30, 20, que serve para auxiliar na organização do seu orçamento.',
        'image': 'assets/images/bkg-card-service-4.png',
        'route': '/metodo-basico',
      },
    ];

    return BaseLayout(
      title: "Página inicial",
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 20 : 32,
              vertical: isMobile ? 32 : 40,
            ),
            constraints: BoxConstraints(
              minHeight: isMobile ? 210 : 300,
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
                Text.rich(
                  TextSpan(
                    text: 'Olá, bem-vindo a ',
                    style: GoogleFonts.poppins(
                      fontSize: isMobile ? 20 : 25,
                      color: AppColors.whiteSmoke,
                    ),
                    children: [
                      TextSpan(
                        text: 'GESTFIN!',
                        style: GoogleFonts.poppins(
                          fontSize: isMobile ? 20 : 25,
                          color: AppColors.whiteSmoke,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Seu novo caminho para se organizar financeiramente de maneira simples e grátis.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: isMobile ? 15 : 22,
                    color: AppColors.whiteSmoke,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              vertical: 20,
              horizontal: isMobile ? 16 : 30,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (screenWidth < 820)
                  Column(
                    children: [
                      _highlightCard(
                        title: 'Conhecer GESTFIN',
                        subtitle: 'Aqui você irá conhecer melhor como a GestFin pode ajudar você a gerir suas despesas.',
                        hovered: hoverBtn1,
                        onHover: (v) => setState(() => hoverBtn1 = v),
                        onTap: () => context.go('/sobre'),
                        isMobile: isMobile,
                      ),
                      const SizedBox(height: 16),
                      _highlightCard(
                        title: 'Preços de ações, criptos e variações',
                        subtitle: 'Aqui você irá poder ver as principais ações, criptos e as variações em tempo real.',
                        hovered: hoverBtn2,
                        onHover: (v) => setState(() => hoverBtn2 = v),
                        onTap: () => context.go('/mercado-de-investimento'),
                        isMobile: isMobile,
                      ),
                    ],
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _highlightCard(
                          title: 'Conhecer GESTFIN',
                          subtitle: 'Aqui você irá conhecer melhor como a GestFin pode ajudar você a gerir suas despesas.',
                          hovered: hoverBtn1,
                          onHover: (v) => setState(() => hoverBtn1 = v),
                          onTap: () => context.go('/sobre'),
                          isMobile: isMobile,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: _highlightCard(
                          title: 'Preços de ações, criptos e variações',
                          subtitle: 'Aqui você irá poder ver as principais ações, criptos e as variações em tempo real.',
                          hovered: hoverBtn2,
                          onHover: (v) => setState(() => hoverBtn2 = v),
                          onTap: () => context.go('/mercado-de-investimento'),
                          isMobile: isMobile,
                        ),
                      ),
                    ],
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'Nossos serviços',
                    style: GoogleFonts.poppins(
                      fontSize: isMobile ? 18 : 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final int columns = isMobile ? 1 : (isTablet ? 2 : 4);
                    const double spacing = 16;
                    final double itemWidth =
                        (constraints.maxWidth - spacing * (columns - 1)) / columns;

                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: serviceCards.map((card) {
                        return SizedBox(
                          width: itemWidth,
                          child: _serviceCard(
                            title: card['title']!,
                            subtitle: card['subtitle']!,
                            imagePath: card['image']!,
                            onTap: () => context.go(card['route']!),
                            isMobile: isMobile,
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _highlightCard({
    required String title,
    required String subtitle,
    required bool hovered,
    required ValueChanged<bool> onHover,
    required VoidCallback onTap,
    required bool isMobile,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onHover: (_) => onHover(true),
      onExit: (_) => onHover(false),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            vertical: isMobile ? 14 : 16,
            horizontal: isMobile ? 16 : 20,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              stops: const [0.05, 0.05],
              colors: [
                AppColors.yellowGold,
                hovered ? AppColors.primary.withOpacity(0.95) : AppColors.primary,
              ],
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        color: AppColors.whiteSmoke,
                        fontSize: isMobile ? 16 : 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        color: AppColors.whiteSmoke,
                        fontSize: isMobile ? 13 : 15,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_outlined,
                size: isMobile ? 30 : 40,
                color: AppColors.whiteSmoke,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _serviceCard({
    required String title,
    required String subtitle,
    required String imagePath,
    required VoidCallback onTap,
    required bool isMobile,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          constraints: BoxConstraints(minHeight: isMobile ? 150 : 200),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(5),
            image: DecorationImage(
              image: AssetImage(imagePath),
              fit: BoxFit.cover,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: isMobile ? 17 : 18,
                  color: AppColors.whiteSmoke,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w300,
                  fontSize: isMobile ? 13 : 14,
                  color: AppColors.whiteSmoke,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
