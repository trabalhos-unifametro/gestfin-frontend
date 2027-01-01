import 'package:flutter/material.dart';
import 'package:gestfin_frontend/providers/index.dart';
import 'package:gestfin_frontend/services/config.dart';
import 'package:gestfin_frontend/services/expenses_service.dart';
import 'package:gestfin_frontend/services/swr_cache.dart';
import 'package:gestfin_frontend/services/user_service.dart';
import 'package:gestfin_frontend/utils/alerts.dart';
import 'package:gestfin_frontend/utils/app_colors.dart';
import 'package:gestfin_frontend/widgets/base/BaseLayout.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class _ExpenseItem {
  final int id;
  final String name;
  final double value;
  final String monthYear;

  const _ExpenseItem({
    required this.id,
    required this.name,
    required this.value,
    this.monthYear = '',
  });

  factory _ExpenseItem.fromMap(Map<String, dynamic> map) {
    return _ExpenseItem(
      id: (map['id'] as num?)?.toInt() ?? 0,
      name: (map['name'] ?? '').toString(),
      value: (map['value'] as num?)?.toDouble() ?? 0.0,
      monthYear: (map['month_year'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'value': value,
        'month_year': monthYear,
      };
}

class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  static const String _cacheKey = 'expenses_snapshot';

  final NumberFormat _brl =
      NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _salaryController = TextEditingController();

  List<_ExpenseItem> _expenses = [];
  double _salary = 0.0;
  bool _isLoading = false;
  bool _isSavingSalary = false;
  bool _showFilter = false;
  String _searchTerm = '';
  bool _editingSalary = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadExpenses();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _salaryController.dispose();
    super.dispose();
  }

  double get _totalExpenses =>
      _expenses.fold(0.0, (sum, item) => sum + item.value);

  double get _remainingValue => _salary - _totalExpenses;

  List<_ExpenseItem> get _filteredExpenses {
    final query = _searchTerm.trim().toLowerCase();
    if (query.isEmpty) return _expenses;
    return _expenses
        .where((e) => e.name.toLowerCase().contains(query))
        .toList();
  }

  double? _parseCurrency(String raw) {
    final cleaned = raw
        .replaceAll('R\$', '')
        .replaceAll(' ', '')
        .replaceAll('.', '')
        .replaceAll(',', '.')
        .trim();
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  String _formatEditableNumber(double value) {
    return value.toStringAsFixed(2).replaceAll('.', ',');
  }

  Future<void> _persistCache() async {
    await SwrCache.write(_cacheKey, {
      'salary': _salary,
      'expenses': _expenses.map((e) => e.toMap()).toList(),
    });
  }

  void _applySnapshot(Map<String, dynamic> data) {
    final double salary = (data['salary'] as num?)?.toDouble() ?? 0.0;
    final List<dynamic> rawList =
        (data['expenses'] is List) ? data['expenses'] as List<dynamic> : [];
    final List<_ExpenseItem> parsed = rawList
        .whereType<Map>()
        .map((m) => _ExpenseItem.fromMap(Map<String, dynamic>.from(m)))
        .toList();

    setState(() {
      _salary = salary;
      _salaryController.text = _formatEditableNumber(salary);
      _expenses = parsed;
    });
  }

  Future<void> _loadExpenses() async {
    final appState = Provider.of<AppState>(context, listen: false);
    final cached = await SwrCache.read(_cacheKey);
    bool hasCache = false;
    if (cached is Map<String, dynamic>) {
      hasCache = true;
      if (mounted) _applySnapshot(cached);
    }

    if (!appState.isLoggedIn) {
      if (mounted) {
        setState(() {
          _salaryController.text = _formatEditableNumber(_salary);
          _isLoading = false;
        });
      }
      return;
    }

    if (!hasCache && mounted) {
      setState(() => _isLoading = true);
    }
    appState.startSync();

    try {
      final res = await ExpensesService().list();
      if (!mounted) return;
      if (res.type == TypeResponse.success && res.response is Map) {
        final map = Map<String, dynamic>.from(res.response as Map);
        _applySnapshot(map);
        await _persistCache();
        appState.finishSyncSuccess();
      } else {
        appState.finishSyncCached();
        if (!hasCache) {
          Alert.show(
            context,
            'Não foi possível carregar suas despesas agora.',
            type: TypeAlert.warning,
            textColor: AppColors.primary,
          );
        }
      }
    } catch (_) {
      if (mounted) appState.finishSyncCached();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveSalary() async {
    final parsed = _parseCurrency(_salaryController.text);
    if (parsed == null || parsed < 0) {
      Alert.show(
        context,
        'Informe um valor válido em "Meu dinheiro".',
        type: TypeAlert.warning,
        textColor: AppColors.primary,
      );
      return;
    }

    final appState = Provider.of<AppState>(context, listen: false);
    setState(() {
      _salary = parsed;
      _editingSalary = false;
      _isSavingSalary = true;
    });
    await _persistCache();

    if (!appState.isLoggedIn) {
      setState(() => _isSavingSalary = false);
      if (!mounted) return;
      Alert.show(
        context,
        'Despesas salvas neste dispositivo! Entre na sua conta para sincronizar na nuvem.',
        type: TypeAlert.success,
        textColor: AppColors.primary,
      );
      return;
    }

    appState.startSync();
    final res = await UserService().saveSalary(parsed);
    if (!mounted) return;
    setState(() => _isSavingSalary = false);

    if (res.type == TypeResponse.success) {
      appState.finishSyncSuccess();
      Alert.show(
        context,
        'Suas despesas e renda foram salvas com sucesso!',
        type: TypeAlert.success,
        textColor: AppColors.primary,
      );
    } else {
      appState.finishSyncCached();
      Alert.show(
        context,
        'Salvo localmente. Não foi possível sincronizar com o servidor agora.',
        type: TypeAlert.warning,
        textColor: AppColors.primary,
      );
    }
  }

  Future<void> _openExpenseModal({_ExpenseItem? editing}) async {
    final nameCtrl = TextEditingController(text: editing?.name ?? '');
    final valueCtrl = TextEditingController(
      text: editing != null ? _formatEditableNumber(editing.value) : '',
    );
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      editing == null ? 'Adicionar despesa' : 'Editar despesa',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.primary),
                    onPressed: saving ? null : () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Despesa',
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: nameCtrl,
                      decoration: InputDecoration(
                        hintText: 'Ex.: Conta de luz, Aluguel, Internet...',
                        filled: true,
                        fillColor: AppColors.whiteSmoke,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Valor (R\$)',
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: valueCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        hintText: 'Ex.: 250,00',
                        prefixText: 'R\$ ',
                        filled: true,
                        fillColor: AppColors.whiteSmoke,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actionsPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              actions: [
                OutlinedButton(
                  onPressed: saving ? null : () => Navigator.of(ctx).pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                  ),
                  child: Text('Cancelar', style: GoogleFonts.poppins()),
                ),
                ElevatedButton(
                  onPressed: saving
                      ? null
                      : () async {
                          final name = nameCtrl.text.trim();
                          final val = _parseCurrency(valueCtrl.text);
                          if (name.isEmpty || val == null || val < 0) {
                            Alert.show(
                              context,
                              'Preencha o nome da despesa e um valor válido.',
                              type: TypeAlert.warning,
                              textColor: AppColors.primary,
                            );
                            return;
                          }
                          setModalState(() => saving = true);
                          final ok = await _submitExpense(
                            editing: editing,
                            name: name,
                            value: val,
                          );
                          setModalState(() => saving = false);
                          if (ok && ctx.mounted) {
                            Navigator.of(ctx).pop();
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.whiteSmoke,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                  ),
                  child: Text(
                    saving ? 'Salvando...' : 'Salvar',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    nameCtrl.dispose();
    valueCtrl.dispose();
  }

  Future<bool> _submitExpense({
    _ExpenseItem? editing,
    required String name,
    required double value,
  }) async {
    final appState = Provider.of<AppState>(context, listen: false);

    if (!appState.isLoggedIn) {
      setState(() {
        if (editing == null) {
          _expenses.insert(
            0,
            _ExpenseItem(
              id: DateTime.now().millisecondsSinceEpoch,
              name: name,
              value: value,
            ),
          );
        } else {
          final idx = _expenses.indexWhere((e) => e.id == editing.id);
          if (idx >= 0) {
            _expenses[idx] = _ExpenseItem(
              id: editing.id,
              name: name,
              value: value,
            );
          }
        }
      });
      await _persistCache();
      return true;
    }

    appState.startSync();
    final res = editing == null
        ? await ExpensesService().create(name: name, value: value)
        : await ExpensesService()
            .update(id: editing.id, name: name, value: value);

    if (!mounted) return false;

    if (res.type == TypeResponse.success && res.response is Map) {
      final created = _ExpenseItem.fromMap(
        Map<String, dynamic>.from(res.response as Map),
      );
      setState(() {
        if (editing == null) {
          _expenses.insert(0, created);
        } else {
          final idx = _expenses.indexWhere((e) => e.id == editing.id);
          if (idx >= 0) _expenses[idx] = created;
        }
      });
      await _persistCache();
      appState.finishSyncSuccess();
      return true;
    }

    appState.finishSyncCached();
    Alert.show(
      context,
      'Não foi possível salvar a despesa no servidor.',
      type: TypeAlert.error,
    );
    return false;
  }

  Future<void> _confirmDeleteExpense(_ExpenseItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text(
          'Excluir despesa',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        content: Text(
          'Deseja realmente excluir "${item.name}" (${_brl.format(item.value)})?',
          style: GoogleFonts.poppins(fontSize: 14, color: AppColors.primary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancelar',
                style: GoogleFonts.poppins(color: AppColors.primary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            child: Text('Excluir', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final appState = Provider.of<AppState>(context, listen: false);

    if (!appState.isLoggedIn) {
      setState(() => _expenses.removeWhere((e) => e.id == item.id));
      await _persistCache();
      return;
    }

    appState.startSync();
    final res = await ExpensesService().remove(item.id);
    if (!mounted) return;

    if (res.type == TypeResponse.success) {
      setState(() => _expenses.removeWhere((e) => e.id == item.id));
      await _persistCache();
      appState.finishSyncSuccess();
    } else {
      appState.finishSyncCached();
      Alert.show(
        context,
        'Não foi possível excluir a despesa agora.',
        type: TypeAlert.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final double width = MediaQuery.of(context).size.width;
    final bool isMobile = width < 600;
    final bool isWide = width >= 960;

    return BaseLayout(
      title: 'Organizar despesas',
      isLoading: _isLoading,
      loadingText: 'Carregando suas despesas...',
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
                image: AssetImage('assets/images/banner-despesas.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Organizar despesas',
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
                    'Adicione primeiro a média de dinheiro que você recebe todo mês e logo após adicione as despesas mensais, tais como conta de luz, água, telefone etc.',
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
                if (!appState.isLoggedIn) _buildGuestBanner(),
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: _buildExpensesCard(isMobile)),
                      const SizedBox(width: 24),
                      SizedBox(width: 350, child: _buildSummaryPanel()),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildExpensesCard(isMobile),
                      const SizedBox(height: 20),
                      _buildSummaryPanel(),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuestBanner() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.yellowGold.withOpacity(0.6)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Text(
            'Modo visitante: suas despesas ficam salvas neste aparelho. Entre para sincronizar na nuvem.',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.whiteSmoke,
            ),
          ),
          TextButton(
            onPressed: () => context.go('/auth/login'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.yellowGold,
            ),
            child: Text(
              'Entrar agora',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.yellowGold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpensesCard(bool isMobile) {
    final visible = _filteredExpenses;

    return Container(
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
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              Text(
                'Minhas despesas',
                style: GoogleFonts.poppins(
                  fontSize: isMobile ? 18 : 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _showFilter = !_showFilter;
                        if (!_showFilter) {
                          _searchController.clear();
                          _searchTerm = '';
                        }
                      });
                    },
                    icon: const Icon(Icons.filter_list, size: 18),
                    label: Text(
                      'Filtrar',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _openExpenseModal(),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(
                      'Adicionar +',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.whiteSmoke,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (_showFilter) ...[
            const SizedBox(height: 14),
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchTerm = value),
              decoration: InputDecoration(
                hintText: 'Filtrar despesa pelo nome...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchTerm.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchTerm = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppColors.whiteSmoke,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Text(
                    'Nome despesa',
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.whiteSmoke,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Valor',
                    textAlign: TextAlign.right,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.whiteSmoke,
                    ),
                  ),
                ),
                SizedBox(
                  width: 88,
                  child: Text(
                    'Ações',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.whiteSmoke,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (visible.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 38, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.whiteSmoke,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 40,
                    color: AppColors.primary.withOpacity(0.45),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _searchTerm.isEmpty
                        ? 'No momento não há despesas adicionadas'
                        : 'Nenhuma despesa encontrada para "$_searchTerm"',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 14.5,
                      color: AppColors.primary.withOpacity(0.75),
                    ),
                  ),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: visible.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: AppColors.whiteSmoke),
              itemBuilder: (context, index) {
                final item = visible[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Text(
                          item.name,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          _brl.format(item.value),
                          textAlign: TextAlign.right,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 88,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              tooltip: 'Editar despesa',
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(
                                Icons.edit_outlined,
                                size: 20,
                                color: AppColors.primary,
                              ),
                              onPressed: () =>
                                  _openExpenseModal(editing: item),
                            ),
                            IconButton(
                              tooltip: 'Excluir despesa',
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 20,
                                color: AppColors.danger,
                              ),
                              onPressed: () => _confirmDeleteExpense(item),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryPanel() {
    final bool isPositive = _remainingValue >= 0;

    return Container(
      padding: const EdgeInsets.all(22),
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'MEU DINHEIRO',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: Colors.black54,
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _editingSalary = !_editingSalary;
                    if (_editingSalary) {
                      _salaryController.text = _formatEditableNumber(_salary);
                    }
                  });
                },
                icon: Icon(
                  _editingSalary ? Icons.check : Icons.edit_outlined,
                  size: 16,
                ),
                label: Text(
                  _editingSalary ? 'Ok' : 'Editar',
                  style: GoogleFonts.poppins(fontSize: 12.5),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
            ],
          ),
          if (_editingSalary)
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 10),
              child: TextField(
                controller: _salaryController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (raw) {
                  final parsed = _parseCurrency(raw);
                  if (parsed != null && parsed >= 0) {
                    setState(() => _salary = parsed);
                  }
                },
                decoration: InputDecoration(
                  prefixText: 'R\$ ',
                  hintText: '0,00',
                  filled: true,
                  fillColor: AppColors.whiteSmoke,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            )
          else
            Text(
              _brl.format(_salary),
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          const Divider(height: 28),
          _summaryRow('QTD. DESPESAS', '${_expenses.length}'),
          const SizedBox(height: 12),
          _summaryRow('VALOR TOTAL', _brl.format(_totalExpenses)),
          const Divider(height: 28),
          Text(
            'TOTAL RESTANTE',
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _brl.format(_remainingValue),
            style: GoogleFonts.poppins(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: isPositive ? AppColors.success : AppColors.danger,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _isSavingSalary ? null : _saveSalary,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.whiteSmoke,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: Text(
              _isSavingSalary ? 'Salvando...' : 'Salvar minhas despesas',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
            color: Colors.black54,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}
