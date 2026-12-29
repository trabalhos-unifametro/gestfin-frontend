import 'package:flutter/material.dart';
import 'package:gestfin_frontend/utils/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';

class Footer extends StatelessWidget {
  const Footer({super.key});

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.of(context).viewPadding.bottom;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        border: Border(
          top: BorderSide(
            color: AppColors.yellowGold,
            width: 2,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        bottom: true,
        child: Container(
          alignment: Alignment.center,
          constraints: const BoxConstraints(minHeight: 64),
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 12,
            bottom: 12 + (bottomInset > 0 ? 8.0 : 0.0),
          ),
          child: Text(
            'Copyright © 2023 GestFin',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: AppColors.whiteSmoke,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}
