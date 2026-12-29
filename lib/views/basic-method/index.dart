import 'package:flutter/material.dart';
import 'package:gestfin_frontend/utils/app_colors.dart';
import 'package:gestfin_frontend/widgets/base/BaseLayout.dart';
import 'package:google_fonts/google_fonts.dart';

class BasicMethodPage extends StatefulWidget {
  const BasicMethodPage({super.key});

  @override
  State<BasicMethodPage> createState() => _BasicMethodPageState();
}

class _BasicMethodPageState extends State<BasicMethodPage> {

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 600;

    return BaseLayout(
      title: "Método simples - 50% 30% 20%",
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
                  image: AssetImage('assets/images/banner-metodo-basico.png'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('50%, 30% e 20%', style: GoogleFonts.poppins(fontSize: isMobile ? 21 : 25, color: AppColors.whiteSmoke, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text('Conheça aqui o método 50, 30, 20, que serve para auxiliar na organização do seu orçamento.', style: GoogleFonts.poppins(fontSize: isMobile ? 14 : 18, color: AppColors.whiteSmoke)),
                ],
              ),
            ),
          ],
        ),
    );
  }
}