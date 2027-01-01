import 'package:flutter/material.dart';
import 'package:gestfin_frontend/utils/app_colors.dart';
import 'package:gestfin_frontend/widgets/base/BaseLayout.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class BasicMethodPage extends StatefulWidget {
  const BasicMethodPage({super.key});

  @override
  State<BasicMethodPage> createState() => _BasicMethodPageState();
}

class _BasicMethodPageState extends State<BasicMethodPage> {
  final TextEditingController _incomeController =
      TextEditingController(text: '3000,00');
  final NumberFormat _brl =
      NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  double _monthlyIncome = 3000.0;

  @override
  void dispose() {
    _incomeController.dispose();
    super.dispose();
  }

  void _onIncomeChanged(String raw) {
    final cleaned = raw
        .replaceAll('R\$', '')
        .replaceAll(' ', '')
        .replaceAll('.', '')
        .replaceAll(',', '.')
        .trim();
    final parsed = double.tryParse(cleaned);
    setState(() {
      _monthlyIncome = (parsed != null && parsed >= 0) ? parsed : 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final bool isMobile = width < 600;

    return BaseLayout(
      title: 'Método simples - 50% 30% 20%',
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
                image: AssetImage('assets/images/banner-metodo-basico.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '50%, 30% e 20%',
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
                    'Conheça aqui o método 50, 30, 20, que serve para auxiliar na organização do seu orçamento mensal.',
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
                _sectionTitle('O que é o método 50-30-20?'),
                const SizedBox(height: 10),
                _textCard(
                  'A regra 50-30-20 é um método prático de planejamento financeiro que divide sua renda mensal líquida em três grandes blocos: 50% para necessidades essenciais, 30% para desejos pessoais e 20% para poupança, reserva de emergência e investimentos. Ele elimina a complexidade de planilhas extensas e cria clareza imediata sobre para onde seu dinheiro está indo.',
                ),
                const SizedBox(height: 20),
                _sectionTitle('Qual é o objetivo?'),
                const SizedBox(height: 10),
                _textCard(
                  'Equilibrar o pagamento das contas do presente com a qualidade de vida no dia a dia e a construção de patrimônio no futuro. Com limites percentuais definidos, você evita gastar além do que ganha e garante constância mensal nos seus investimentos.',
                ),
                const SizedBox(height: 24),
                _sectionTitle('Como aplicar na prática'),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final bool stacked = constraints.maxWidth < 860;
                    final cards = [
                      _pillarCard(
                        percent: '50%',
                        title: 'Necessidades essenciais',
                        accent: AppColors.primary,
                        description:
                            'Gastos indispensáveis para manter sua rotina: aluguel ou financiamento, contas de água, energia, internet, alimentação básica, transporte e saúde.',
                      ),
                      _pillarCard(
                        percent: '30%',
                        title: 'Desejos pessoais',
                        accent: AppColors.yellowGold,
                        description:
                            'Estilo de vida e lazer: restaurantes, viagens, streamings, hobbies, compras não essenciais e momentos de descanso sem culpa.',
                      ),
                      _pillarCard(
                        percent: '20%',
                        title: 'Poupança e investimentos',
                        accent: AppColors.success,
                        description:
                            'Construção do futuro: reserva de emergência, quitação antecipada de dívidas, metas financeiras e aportes mensais em investimentos.',
                      ),
                    ];

                    if (stacked) {
                      return Column(
                        children: [
                          for (int i = 0; i < cards.length; i++) ...[
                            cards[i],
                            if (i < cards.length - 1)
                              const SizedBox(height: 14),
                          ],
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: cards[0]),
                        const SizedBox(width: 16),
                        Expanded(child: cards[1]),
                        const SizedBox(width: 16),
                        Expanded(child: cards[2]),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 26),
                _sectionTitle('Exemplo prático (simule com sua renda)'),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(isMobile ? 16 : 22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Informe sua renda líquida mensal para ver a divisão sugerida:',
                        style: GoogleFonts.poppins(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 320),
                        child: TextField(
                          controller: _incomeController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: _onIncomeChanged,
                          decoration: InputDecoration(
                            prefixText: 'R\$ ',
                            labelText: 'Renda mensal',
                            filled: true,
                            fillColor: AppColors.whiteSmoke,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 16,
                        runSpacing: 12,
                        children: [
                          _simulationChip(
                            '50% Essenciais',
                            _brl.format(_monthlyIncome * 0.50),
                            AppColors.primary,
                          ),
                          _simulationChip(
                            '30% Desejos pessoais',
                            _brl.format(_monthlyIncome * 0.30),
                            AppColors.yellowGold,
                          ),
                          _simulationChip(
                            '20% Investimentos',
                            _brl.format(_monthlyIncome * 0.20),
                            AppColors.success,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 21,
        fontWeight: FontWeight.w700,
        color: AppColors.primary,
      ),
    );
  }

  Widget _textCard(String body) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        body,
        style: GoogleFonts.poppins(
          fontSize: 15,
          height: 1.6,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _pillarCard({
    required String percent,
    required String title,
    required Color accent,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border(top: BorderSide(color: accent, width: 4)),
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
          Text(
            percent,
            style: GoogleFonts.poppins(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              height: 1.5,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _simulationChip(String label, String value, Color accent) {
    return Container(
      constraints: const BoxConstraints(minWidth: 210),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.whiteSmoke,
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: accent, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
