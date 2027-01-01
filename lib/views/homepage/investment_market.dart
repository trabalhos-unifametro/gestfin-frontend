import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:gestfin_frontend/providers/index.dart';
import 'package:gestfin_frontend/services/swr_cache.dart';
import 'package:gestfin_frontend/utils/app_colors.dart';
import 'package:gestfin_frontend/widgets/base/BaseLayout.dart';
import 'package:gestfin_frontend/widgets/components/table_simple.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';

class _CryptoQuote {
  final String name;
  final String symbol;
  final double marketCap;
  final double price;
  final double change24h;

  const _CryptoQuote({
    required this.name,
    required this.symbol,
    required this.marketCap,
    required this.price,
    required this.change24h,
  });

  factory _CryptoQuote.fromMap(Map<String, dynamic> map) {
    return _CryptoQuote(
      name: (map['name'] ?? '').toString(),
      symbol: (map['symbol'] ?? '').toString().toUpperCase(),
      marketCap: (map['market_cap'] as num?)?.toDouble() ?? 0.0,
      price: (map['current_price'] as num?)?.toDouble() ?? 0.0,
      change24h:
          (map['price_change_percentage_24h'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'symbol': symbol,
        'market_cap': marketCap,
        'current_price': price,
        'price_change_percentage_24h': change24h,
      };
}

class _StockQuote {
  final String ticker;
  final String company;
  final double price;
  final double change24h;

  const _StockQuote({
    required this.ticker,
    required this.company,
    required this.price,
    required this.change24h,
  });
}

class InvestmentmarketPage extends StatefulWidget {
  const InvestmentmarketPage({super.key});

  @override
  State<InvestmentmarketPage> createState() => _InvestmentmarketPageState();
}

class _InvestmentmarketPageState extends State<InvestmentmarketPage> {
  static const String _cryptoCacheKey = 'market_crypto_brl';

  final NumberFormat _brl =
      NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
  final NumberFormat _compactBrl =
      NumberFormat.compactCurrency(locale: 'pt_BR', symbol: 'R\$');

  static const List<_CryptoQuote> _fallbackCryptos = [
    _CryptoQuote(
      name: 'Bitcoin',
      symbol: 'BTC',
      marketCap: 9850000000000,
      price: 498500.00,
      change24h: 2.34,
    ),
    _CryptoQuote(
      name: 'Ethereum',
      symbol: 'ETH',
      marketCap: 1920000000000,
      price: 15840.00,
      change24h: 1.48,
    ),
    _CryptoQuote(
      name: 'Solana',
      symbol: 'SOL',
      marketCap: 460000000000,
      price: 925.40,
      change24h: 3.12,
    ),
    _CryptoQuote(
      name: 'BNB',
      symbol: 'BNB',
      marketCap: 510000000000,
      price: 3490.00,
      change24h: -0.65,
    ),
    _CryptoQuote(
      name: 'XRP',
      symbol: 'XRP',
      marketCap: 730000000000,
      price: 12.85,
      change24h: 1.92,
    ),
    _CryptoQuote(
      name: 'Cardano',
      symbol: 'ADA',
      marketCap: 145000000000,
      price: 4.18,
      change24h: -1.42,
    ),
  ];

  static const List<_StockQuote> _referenceStocks = [
    _StockQuote(
      ticker: 'PETR4',
      company: 'Petrobras PN',
      price: 37.82,
      change24h: 1.45,
    ),
    _StockQuote(
      ticker: 'VALE3',
      company: 'Vale ON',
      price: 58.90,
      change24h: -0.78,
    ),
    _StockQuote(
      ticker: 'ITUB4',
      company: 'Itaú Unibanco PN',
      price: 34.65,
      change24h: 0.92,
    ),
    _StockQuote(
      ticker: 'WEGE3',
      company: 'WEG ON',
      price: 52.40,
      change24h: 1.84,
    ),
    _StockQuote(
      ticker: 'BBAS3',
      company: 'Banco do Brasil ON',
      price: 27.15,
      change24h: 0.64,
    ),
    _StockQuote(
      ticker: 'ABEV3',
      company: 'Ambev ON',
      price: 12.35,
      change24h: -0.41,
    ),
  ];

  List<_CryptoQuote> _cryptos = _fallbackCryptos;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCryptoQuotes();
    });
  }

  Future<void> _loadCryptoQuotes() async {
    final appState = Provider.of<AppState>(context, listen: false);
    final cached = await SwrCache.read(_cryptoCacheKey);
    bool hasCache = false;
    if (cached is List && cached.isNotEmpty) {
      hasCache = true;
      final parsed = cached
          .whereType<Map>()
          .map((m) => _CryptoQuote.fromMap(Map<String, dynamic>.from(m)))
          .toList();
      if (parsed.isNotEmpty && mounted) {
        setState(() => _cryptos = parsed);
      }
    }

    if (!hasCache && mounted) {
      setState(() => _isLoading = true);
    }
    appState.startSync();

    try {
      final uri = Uri.parse(
        'https://api.coingecko.com/api/v3/coins/markets'
        '?vs_currency=brl'
        '&ids=bitcoin,ethereum,solana,binancecoin,ripple,cardano'
        '&order=market_cap_desc'
        '&per_page=10&page=1&sparkline=false',
      );
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 12));

      if (!mounted) return;
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List && decoded.isNotEmpty) {
          final fresh = decoded
              .whereType<Map>()
              .map((m) => _CryptoQuote.fromMap(Map<String, dynamic>.from(m)))
              .toList();
          setState(() => _cryptos = fresh);
          await SwrCache.write(
            _cryptoCacheKey,
            fresh.map((c) => c.toMap()).toList(),
          );
          appState.finishSyncSuccess();
          return;
        }
      }
      appState.finishSyncCached();
    } catch (_) {
      if (mounted) appState.finishSyncCached();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _variationCell(double value) {
    final bool isPositive = value >= 0;
    final Color color = isPositive ? AppColors.success : AppColors.danger;
    final String sign = isPositive ? '+' : '';
    final String formatted =
        '$sign${value.toStringAsFixed(2).replaceAll('.', ',')}%';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          formatted,
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        const SizedBox(width: 6),
        Icon(
          isPositive ? MdiIcons.arrowUpCircle : MdiIcons.arrowDownCircle,
          size: 16,
          color: color,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 600;

    final List<String> cryptoHeaders = [
      'Moeda',
      'Valor de mercado',
      'Preço (R\$)',
      'Variação 24h',
    ];

    final List<List<Widget>> cryptoRows = _cryptos.map((c) {
      return [
        Text(
          '${c.name} (${c.symbol})',
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
        Text(
          _compactBrl.format(c.marketCap),
          style: GoogleFonts.poppins(fontSize: 12.5, color: AppColors.primary),
        ),
        Text(
          _brl.format(c.price),
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: AppColors.primary,
          ),
        ),
        _variationCell(c.change24h),
      ];
    }).toList();

    final List<String> stockHeaders = [
      'Ação',
      'Empresa',
      'Preço ref. (R\$)',
      'Variação 24h',
    ];

    final List<List<Widget>> stockRows = _referenceStocks.map((s) {
      return [
        Text(
          s.ticker,
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        Text(
          s.company,
          style: GoogleFonts.poppins(fontSize: 12.5, color: AppColors.primary),
        ),
        Text(
          _brl.format(s.price),
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: AppColors.primary,
          ),
        ),
        _variationCell(s.change24h),
      ];
    }).toList();

    return BaseLayout(
      title: 'Criptomoedas e Ações',
      isLoading: _isLoading,
      loadingText: 'Atualizando cotações de mercado...',
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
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
                image: AssetImage('assets/images/banner-criptos.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Criptomoedas e Ações',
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
                    'Acompanhe as principais criptomoedas em reais e uma seleção de ações da B3 com variação em 24 horas.',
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
              vertical: 24,
              horizontal: isMobile ? 16 : 30,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Text(
                      'Principais criptomoedas',
                      style: GoogleFonts.poppins(
                        fontSize: isMobile ? 19 : 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: _loadCryptoQuotes,
                      icon: const Icon(Icons.refresh, size: 17),
                      label: Text(
                        'Atualizar cotações',
                        style: GoogleFonts.poppins(fontSize: 13),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TableSimple(
                  sHeaders: cryptoHeaders,
                  wItems: cryptoRows,
                ),
                const SizedBox(height: 32),
                Text(
                  'Principais ações',
                  style: GoogleFonts.poppins(
                    fontSize: isMobile ? 19 : 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                TableSimple(
                  sHeaders: stockHeaders,
                  wItems: stockRows,
                ),
                const SizedBox(height: 12),
                Text(
                  'Cotações de criptomoedas consultadas via CoinGecko com cache local; ações listadas com valores ilustrativos de referência educacional.',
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
}
