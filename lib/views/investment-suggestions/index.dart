import 'package:flutter/material.dart';
import 'package:gestfin_frontend/utils/app_colors.dart';
import 'package:gestfin_frontend/widgets/base/BaseLayout.dart';
import 'package:google_fonts/google_fonts.dart';

class InvestmentSuggestionsPage extends StatefulWidget {
  const InvestmentSuggestionsPage({super.key});

  @override
  State<InvestmentSuggestionsPage> createState() => _InvestmentSuggestionsPageState();
}

class _InvestmentSuggestionsPageState extends State<InvestmentSuggestionsPage> {

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 600;

    return BaseLayout(
        title: "Investimentos",
        body: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 30, vertical: 24),
              width: double.infinity,
              constraints: BoxConstraints(
                minHeight: isMobile ? 190 : 280,
              ),
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/banner-investimentos.png'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Sugestões de investimento', style: GoogleFonts.poppins(fontSize: isMobile ? 21 : 25, color: AppColors.whiteSmoke, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text('Aqui vamos nos basear no seu perfil para encontrarmos os melhores investimentos de acordo com o seu gosto.', style: GoogleFonts.poppins(fontSize: isMobile ? 14 : 18, color: AppColors.whiteSmoke)),
                ],
              ),
            ),
          ],
        ),
    );
  }
}