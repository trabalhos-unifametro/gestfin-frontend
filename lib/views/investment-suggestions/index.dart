import 'package:flutter/material.dart';
import 'package:gestfin_frontend/utils/app_colors.dart';
import 'package:gestfin_frontend/widgets/base/BaseLayout.dart';
import 'package:google_fonts/google_fonts.dart';

enum _InvestorProfile { conservador, moderado, arrojado }

class _InvestmentOption {
  final String title;
  final String category;
  final String risk;
  final String liquidity;
  final String horizon;
  final String description;

  const _InvestmentOption({
    required this.title,
    required this.category,
    required this.risk,
    required this.liquidity,
    required this.horizon,
    required this.description,
  });
}

class InvestmentSuggestionsPage extends StatefulWidget {
  const InvestmentSuggestionsPage({super.key});

  @override
  State<InvestmentSuggestionsPage> createState() =>
      _InvestmentSuggestionsPageState();
}

class _InvestmentSuggestionsPageState extends State<InvestmentSuggestionsPage> {
  _InvestorProfile _selected = _InvestorProfile.conservador;

  static const Map<_InvestorProfile, String> _profileTitles = {
    _InvestorProfile.conservador: 'Conservador',
    _InvestorProfile.moderado: 'Moderado',
    _InvestorProfile.arrojado: 'Arrojado',
  };

  static const Map<_InvestorProfile, String> _profileSummaries = {
    _InvestorProfile.conservador:
        'Prioriza segurança, previsibilidade e liquidez. Ideal para reserva de emergência e objetivos de curto prazo.',
    _InvestorProfile.moderado:
        'Busca equilíbrio entre proteção do patrimônio e maior rentabilidade no médio prazo, aceitando oscilações controladas.',
    _InvestorProfile.arrojado:
        'Foco em crescimento de patrimônio no longo prazo com maior exposição à renda variável e tolerância à volatilidade.',
  };

  static const Map<_InvestorProfile, List<_InvestmentOption>> _catalog = {
    _InvestorProfile.conservador: [
      _InvestmentOption(
        title: 'Tesouro Selic',
        category: 'Renda Fixa Pública',
        risk: 'Baixo',
        liquidity: 'Diária (D+0/D+1)',
        horizon: 'Curto prazo',
        description:
            'Título público pós-fixado atrelado à taxa Selic. Excelente porta de entrada para montar sua reserva de emergência.',
      ),
      _InvestmentOption(
        title: 'CDB 100% CDI (Liquidez Diária)',
        category: 'Renda Fixa Bancária',
        risk: 'Baixo',
        liquidity: 'Diária',
        horizon: 'Curto prazo',
        description:
            'Emitido por bancos com garantia do FGC até os limites vigentes. Rende mais que a poupança mantendo fácil resgate.',
      ),
      _InvestmentOption(
        title: 'LCI / LCA',
        category: 'Isento de IR',
        risk: 'Baixo',
        liquidity: 'No vencimento',
        horizon: 'Médio prazo',
        description:
            'Letras de Crédito Imobiliário e do Agronegócio isentas de Imposto de Renda para pessoa física.',
      ),
      _InvestmentOption(
        title: 'Fundo DI Taxa Zero',
        category: 'Fundo de Renda Fixa',
        risk: 'Baixo',
        liquidity: 'Diária',
        horizon: 'Curto prazo',
        description:
            'Acompanha o CDI com gestão profissional e aplicação inicial acessível.',
      ),
    ],
    _InvestorProfile.moderado: [
      _InvestmentOption(
        title: 'Tesouro IPCA+',
        category: 'Proteção contra Inflação',
        risk: 'Médio',
        liquidity: 'Diária (marcação a mercado)',
        horizon: 'Médio/Longo prazo',
        description:
            'Combina taxa fixa + variação da inflação (IPCA), preservando o poder de compra ao longo dos anos.',
      ),
      _InvestmentOption(
        title: 'Fundos Imobiliários (FIIs)',
        category: 'Renda Variável Imobiliária',
        risk: 'Médio',
        liquidity: 'Bolsa (D+2)',
        horizon: 'Médio/Longo prazo',
        description:
            'Permite investir em imóveis comerciais e logísticos com distribuição mensal de rendimentos.',
      ),
      _InvestmentOption(
        title: 'Fundos Multimercado',
        category: 'Gestão Diversificada',
        risk: 'Médio',
        liquidity: 'D+15 a D+30',
        horizon: 'Médio prazo',
        description:
            'Diversifica entre juros, moedas e ações sob gestão ativa para suavizar oscilações.',
      ),
      _InvestmentOption(
        title: 'Debêntures Incentivadas',
        category: 'Crédito Privado Isento',
        risk: 'Médio',
        liquidity: 'No vencimento / secundário',
        horizon: 'Médio/Longo prazo',
        description:
            'Títulos de infraestrutura com isenção de IR e rentabilidade acima dos títulos públicos.',
      ),
    ],
    _InvestorProfile.arrojado: [
      _InvestmentOption(
        title: 'Ações de Dividendos (B3)',
        category: 'Renda Variável',
        risk: 'Alto',
        liquidity: 'Bolsa (D+2)',
        horizon: 'Longo prazo',
        description:
            'Participação em empresas consolidadas que distribuem parte relevante do lucro em dividendos.',
      ),
      _InvestmentOption(
        title: 'ETFs Globais (ex.: IVVB11)',
        category: 'Exposição Internacional',
        risk: 'Alto',
        liquidity: 'Bolsa (D+2)',
        horizon: 'Longo prazo',
        description:
            'Diversificação instantânea nas maiores empresas do mundo com proteção cambial em dólar.',
      ),
      _InvestmentOption(
        title: 'Small Caps',
        category: 'Crescimento',
        risk: 'Alto',
        liquidity: 'Bolsa (D+2)',
        horizon: 'Longo prazo',
        description:
            'Empresas menores com alto potencial de valorização, porém maior volatilidade no curto prazo.',
      ),
      _InvestmentOption(
        title: 'Criptoativos (Alocação controlada)',
        category: 'Ativos Digitais',
        risk: 'Muito alto',
        liquidity: '24/7',
        horizon: 'Longo prazo',
        description:
            'Pequena parcela da carteira em ativos digitais como Bitcoin ou Ethereum para diversificação assimétrica.',
      ),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 600;
    final options = _catalog[_selected] ?? const [];

    return BaseLayout(
      title: 'Sugestões de investimento',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 16 : 30,
              vertical: 24,
            ),
            width: double.infinity,
            constraints: BoxConstraints(minHeight: isMobile ? 180 : 250),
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
                Text(
                  'Sugestões de investimento',
                  style: GoogleFonts.poppins(
                    fontSize: isMobile ? 21 : 26,
                    color: AppColors.whiteSmoke,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Text(
                    'Escolha o perfil que mais combina com seus objetivos para conhecer alternativas compatíveis com seu momento financeiro.',
                    style: GoogleFonts.poppins(
                      fontSize: isMobile ? 13.5 : 17,
                      color: AppColors.whiteSmoke,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 16 : 30,
              vertical: 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selecione seu perfil de investidor',
                  style: GoogleFonts.poppins(
                    fontSize: isMobile ? 18 : 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _InvestorProfile.values.map((profile) {
                    final bool active = _selected == profile;
                    return ChoiceChip(
                      label: Text(
                        _profileTitles[profile]!,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: active
                              ? AppColors.yellowGold
                              : AppColors.primary,
                        ),
                      ),
                      selected: active,
                      selectedColor: AppColors.primary,
                      backgroundColor: Colors.white,
                      side: BorderSide(
                        color: active ? AppColors.primary : Colors.black26,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      onSelected: (_) => setState(() => _selected = profile),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _profileSummaries[_selected]!,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: AppColors.whiteSmoke,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final double itemWidth = constraints.maxWidth >= 900
                        ? (constraints.maxWidth - 20) / 2
                        : constraints.maxWidth;
                    return Wrap(
                      spacing: 20,
                      runSpacing: 18,
                      children: options
                          .map((opt) => SizedBox(
                                width: itemWidth,
                                child: _investmentCard(opt),
                              ))
                          .toList(),
                    );
                  },
                ),
                const SizedBox(height: 20),
                Text(
                  'Conteúdo meramente educacional. Antes de investir, avalie seus objetivos, prazo e tolerância a risco.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _investmentCard(_InvestmentOption opt) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                opt.title,
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  opt.category,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.yellowGold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            opt.description,
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              height: 1.5,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _metaTag('Risco: ${opt.risk}'),
              _metaTag('Liquidez: ${opt.liquidity}'),
              _metaTag('Prazo: ${opt.horizon}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metaTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.whiteSmoke,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
