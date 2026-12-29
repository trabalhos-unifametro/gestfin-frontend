import 'package:flutter/material.dart';
import 'package:gestfin_frontend/utils/app_colors.dart';
import 'package:gestfin_frontend/widgets/base/BaseLayout.dart';
import 'package:google_fonts/google_fonts.dart';

class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 600;

    return BaseLayout(
      title: "Minhas Despesas",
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
                image: AssetImage('assets/images/banner-despesas.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Organizar despesas', style: GoogleFonts.poppins(fontSize: isMobile ? 21 : 25, color: AppColors.whiteSmoke, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('Adicione primeiro a média de dinheiro que você recebe todo mês e logo após adicione as despesas mensais, tais como conta de luz, água, telefone etc.', style: GoogleFonts.poppins(fontSize: isMobile ? 14 : 18, color: AppColors.whiteSmoke)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}