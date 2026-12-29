import 'package:flutter/material.dart';
import 'package:gestfin_frontend/utils/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';

class Footer extends StatelessWidget {
  const Footer({super.key});

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.of(context).viewPadding.bottom;

    return Container(
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
        color: AppColors.whiteSmoke,
        border: Border(
          top: BorderSide(
            color: Colors.black.withOpacity(0.3),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        bottom: true,
        child: Container(
          alignment: Alignment.center,
          constraints: const BoxConstraints(minHeight: 70),
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 12,
            bottom: 12 + (bottomInset > 0 ? 8.0 : 0.0),
          ),
          child: Text(
            'Copyright © 2023 GestFin',
            style: GoogleFonts.poppins(color: AppColors.primary, fontSize: 15),
          ),
        ),
      ),
    );
  }
}
