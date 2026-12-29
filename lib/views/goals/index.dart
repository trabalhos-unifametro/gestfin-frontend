import 'package:flutter/material.dart';
import 'package:gestfin_frontend/utils/app_colors.dart';
import 'package:gestfin_frontend/widgets/base/BaseLayout.dart';
import 'package:google_fonts/google_fonts.dart';

class GoalsPage extends StatefulWidget {
  const GoalsPage({super.key});

  @override
  State<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> {

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 600;

    return BaseLayout(
      title: "Meus Objetivos",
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
                image: AssetImage('assets/images/banner-objetivos.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Meus objetivos', style: GoogleFonts.poppins(fontSize: isMobile ? 21 : 25, color: AppColors.whiteSmoke, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('Adicione objetivos, metas ou projeções que você deseja alcançar e informe o valor que deseja reservar por mês para ver em quanto tempo irá realizá-lo.', style: GoogleFonts.poppins(fontSize: isMobile ? 14 : 18, color: AppColors.whiteSmoke)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}