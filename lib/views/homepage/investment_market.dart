import 'package:flutter/material.dart';
import 'package:gestfin_frontend/utils/app_colors.dart';
import 'package:gestfin_frontend/widgets/base/BaseLayout.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';

import '../../widgets/components/table_simple.dart';

class InvestmentmarketPage extends StatefulWidget {
  const InvestmentmarketPage({super.key});

  @override
  State<InvestmentmarketPage> createState() => _InvestmentmarketPageState();
}

class _InvestmentmarketPageState extends State<InvestmentmarketPage> {

  final List<String> headerCryptoCurrency = [
    'Moeda',
    'Valor de mercado',
    'Valor de mercado',
    'Preço R\$ (P/ uni.)',
  ];

  final List<List<Widget>> itemsCryptoCurrency = [
    [
      Text('Moeda 1', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary),),
      Text('R\$ 100.000.000,00', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary),),
      Text('R\$ 63,90', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary),),
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('+ 3,76%', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.success),),
          const SizedBox(width: 8,),
          Icon(
            MdiIcons.arrowUpCircle,
            size: 15,
            color: AppColors.success,
          )
        ],
      ),
    ],
    [
      Text('Moeda 1', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary),),
      Text('R\$ 100.000.000,00', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary),),
      Text('R\$ 63,90', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary),),
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('+ 3,76%', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.success),),
          const SizedBox(width: 8,),
          Icon(
            MdiIcons.arrowUpCircle,
            size: 15,
            color: AppColors.success,
          )
        ],
      ),
    ],
    [
      Text('Moeda 1', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary),),
      Text('R\$ 100.000.000,00', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary),),
      Text('R\$ 63,90', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary),),
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('+ 3,76%', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.success),),
          const SizedBox(width: 8,),
          Icon(
            MdiIcons.arrowUpCircle,
            size: 15,
            color: AppColors.success,
          )
        ],
      ),
    ],
    [
      Text('Moeda 1', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary),),
      Text('R\$ 100.000.000,00', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary),),
      Text('R\$ 63,90', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary),),
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('+ 3,76%', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.success),),
          const SizedBox(width: 8,),
          Icon(
            MdiIcons.arrowUpCircle,
            size: 15,
            color: AppColors.success,
          )
        ],
      ),
    ],
    [
      Text('Moeda 1', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary),),
      Text('R\$ 100.000.000,00', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary),),
      Text('R\$ 63,90', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary),),
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('+ 3,76%', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.success),),
          const SizedBox(width: 8,),
          Icon(
            MdiIcons.arrowUpCircle,
            size: 15,
            color: AppColors.success,
          )
        ],
      ),
    ],
    [
      Text('Moeda 2', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary),),
      Text('R\$ 105.000.000,00', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary),),
      Text('R\$ 87,11', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary),),
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('- 3,76%', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.danger),),
          const SizedBox(width: 8,),
          Icon(
            MdiIcons.arrowDownCircle,
            size: 15,
            color: AppColors.danger,
          )
        ],
      ),
    ]
  ];

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 600;

    return BaseLayout(
      title: "Criptomoedas",
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 30, vertical: 24),
            width: double.infinity,
            constraints: BoxConstraints(
              minHeight: isMobile ? 190 : 280,
            ),
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/banner-criptos.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Criptomoedas e Ações', style: GoogleFonts.poppins(fontSize: isMobile ? 21 : 25, color: AppColors.whiteSmoke, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('Aqui você irá poder ver as principais ações, criptos e as variações em tempo real.', style: GoogleFonts.poppins(fontSize: isMobile ? 14 : 18, color: AppColors.whiteSmoke)),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 20, horizontal: isMobile ? 16 : 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Principais criptomoedas', style: GoogleFonts.poppins(fontSize: 22),),
                const SizedBox(height: 10,),
                TableSimple(
                  sHeaders: headerCryptoCurrency,
                  wItems: itemsCryptoCurrency,
                )
              ],
            ),
          )
        ],
      )
    );
  }
}