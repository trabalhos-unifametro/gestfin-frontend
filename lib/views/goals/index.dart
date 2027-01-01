import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:gestfin_frontend/providers/index.dart';
import 'package:gestfin_frontend/services/config.dart';
import 'package:gestfin_frontend/services/goals_service.dart';
import 'package:gestfin_frontend/services/swr_cache.dart';
import 'package:gestfin_frontend/utils/alerts.dart';
import 'package:gestfin_frontend/utils/app_colors.dart';
import 'package:gestfin_frontend/widgets/base/BaseLayout.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:provider/provider.dart';

class _GoalItem {
  final int id;
  final String name;
  final double value;
  final double savedValue;
  final String deadlineDate;
  final bool completed;

  const _GoalItem({
    required this.id,
    required this.name,
    required this.value,
    required this.savedValue,
    required this.deadlineDate,
    required this.completed,
  });

  factory _GoalItem.fromMap(Map<String, dynamic> map) {
    return _GoalItem(
      id: (map['id'] as num?)?.toInt() ?? 0,
      name: (map['name'] ?? '').toString(),
      value: (map['value'] as num?)?.toDouble() ?? 0.0,
      savedValue: (map['saved_value'] as num?)?.toDouble() ?? 0.0,
      deadlineDate: (map['deadline_date'] ?? '').toString(),
      completed: map['completed'] == true,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'value': value,
        'saved_value': savedValue,
        'deadline_date': deadlineDate,
        'completed': completed,
      };
}

class GoalsPage extends StatefulWidget {
  const GoalsPage({super.key});

  @override
  State<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> {
  static const String _cacheKey = 'goals_snapshot';

  final NumberFormat _brl =
      NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
  final TextEditingController _searchController = TextEditingController();

  List<_GoalItem> _goals = [];
  bool _isLoading = false;
  bool _showFilter = false;
  String _searchTerm = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadGoals();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  double get _totalExpected =>
      _goals.fold(0.0, (sum, g) => sum + g.value);

  double get _totalSaved => _goals.fold(
        0.0,
        (sum, g) => sum + (g.completed ? g.value : math.min(g.savedValue, g.value)),
      );

  double get _totalMissing => math.max(0.0, _totalExpected - _totalSaved);

  List<_GoalItem> get _filteredGoals {
    final q = _searchTerm.trim().toLowerCase();
    if (q.isEmpty) return _goals;
    return _goals.where((g) => g.name.toLowerCase().contains(q)).toList();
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
    await SwrCache.write(
      _cacheKey,
      _goals.map((g) => g.toMap()).toList(),
    );
  }

  void _applyList(List<dynamic> rawList) {
    final parsed = rawList
        .whereType<Map>()
        .map((m) => _GoalItem.fromMap(Map<String, dynamic>.from(m)))
        .toList();
    setState(() => _goals = parsed);
  }

  Future<void> _loadGoals() async {
    final appState = Provider.of<AppState>(context, listen: false);
    final cached = await SwrCache.read(_cacheKey);
    bool hasCache = false;
    if (cached is List) {
      hasCache = true;
      if (mounted) _applyList(cached);
    }

    if (!appState.isLoggedIn) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    if (!hasCache && mounted) {
      setState(() => _isLoading = true);
    }
    appState.startSync();

    try {
      final res = await GoalsService().list();
      if (!mounted) return;
      if (res.type == TypeResponse.success && res.response is List) {
        _applyList(res.response as List<dynamic>);
        await _persistCache();
        appState.finishSyncSuccess();
      } else {
        appState.finishSyncCached();
        if (!hasCache) {
          Alert.show(
            context,
            'Não foi possível carregar seus objetivos agora.',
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

  Future<void> _openGoalModal({_GoalItem? editing}) async {
    final nameCtrl = TextEditingController(text: editing?.name ?? '');
    final valueCtrl = TextEditingController(
      text: editing != null ? _formatEditableNumber(editing.value) : '',
    );
    final savedCtrl = TextEditingController(
      text: editing != null ? _formatEditableNumber(editing.savedValue) : '0,00',
    );
    final deadlineCtrl =
        TextEditingController(text: editing?.deadlineDate ?? '');
    final dateMask = MaskTextInputFormatter(
      mask: '##/##/####',
      filter: {'#': RegExp(r'[0-9]')},
      initialText: editing?.deadlineDate ?? '',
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
                      editing == null
                          ? 'Adicionar objetivo'
                          : 'Editar objetivo',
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
                width: 440,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _fieldLabel('Objetivo'),
                      const SizedBox(height: 6),
                      TextField(
                        controller: nameCtrl,
                        decoration: _inputDecoration(
                          'Ex.: Reserva de emergência, Viagem, Notebook...',
                        ),
                      ),
                      const SizedBox(height: 14),
                      _fieldLabel('Valor estimado (R\$)'),
                      const SizedBox(height: 6),
                      TextField(
                        controller: valueCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: _inputDecoration(
                          'Ex.: 5000,00',
                          prefixText: 'R\$ ',
                        ),
                      ),
                      const SizedBox(height: 14),
                      _fieldLabel('Valor guardado até agora (R\$)'),
                      const SizedBox(height: 6),
                      TextField(
                        controller: savedCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: _inputDecoration(
                          'Ex.: 1200,00',
                          prefixText: 'R\$ ',
                        ),
                      ),
                      const SizedBox(height: 14),
                      _fieldLabel('Prazo estimado (DD/MM/AAAA)'),
                      const SizedBox(height: 6),
                      TextField(
                        controller: deadlineCtrl,
                        inputFormatters: [dateMask],
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration('Ex.: 31/12/2026'),
                      ),
                    ],
                  ),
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
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  child: Text('Cancelar', style: GoogleFonts.poppins()),
                ),
                ElevatedButton(
                  onPressed: saving
                      ? null
                      : () async {
                          final name = nameCtrl.text.trim();
                          final val = _parseCurrency(valueCtrl.text);
                          final saved =
                              _parseCurrency(savedCtrl.text) ?? 0.0;
                          final deadline = deadlineCtrl.text.trim();
                          if (name.isEmpty || val == null || val <= 0) {
                            Alert.show(
                              context,
                              'Informe o nome e um valor estimado maior que zero.',
                              type: TypeAlert.warning,
                              textColor: AppColors.primary,
                            );
                            return;
                          }
                          setModalState(() => saving = true);
                          final ok = await _submitGoal(
                            editing: editing,
                            name: name,
                            value: val,
                            savedValue: saved < 0 ? 0.0 : saved,
                            deadlineDate: deadline,
                          );
                          setModalState(() => saving = false);
                          if (ok && ctx.mounted) Navigator.of(ctx).pop();
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.whiteSmoke,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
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
    savedCtrl.dispose();
    deadlineCtrl.dispose();
  }

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        color: AppColors.primary,
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, {String? prefixText}) {
    return InputDecoration(
      hintText: hint,
      prefixText: prefixText,
      filled: true,
      fillColor: AppColors.whiteSmoke,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide.none,
      ),
    );
  }

  Future<bool> _submitGoal({
    _GoalItem? editing,
    required String name,
    required double value,
    required double savedValue,
    required String deadlineDate,
  }) async {
    final appState = Provider.of<AppState>(context, listen: false);
    final bool completed = savedValue >= value && value > 0;

    if (!appState.isLoggedIn) {
      setState(() {
        if (editing == null) {
          _goals.insert(
            0,
            _GoalItem(
              id: DateTime.now().millisecondsSinceEpoch,
              name: name,
              value: value,
              savedValue: savedValue,
              deadlineDate: deadlineDate,
              completed: completed,
            ),
          );
        } else {
          final idx = _goals.indexWhere((g) => g.id == editing.id);
          if (idx >= 0) {
            _goals[idx] = _GoalItem(
              id: editing.id,
              name: name,
              value: value,
              savedValue: savedValue,
              deadlineDate: deadlineDate,
              completed: completed,
            );
          }
        }
      });
      await _persistCache();
      return true;
    }

    appState.startSync();
    final res = editing == null
        ? await GoalsService().create(
            name: name,
            value: value,
            savedValue: savedValue,
            deadlineDate: deadlineDate,
          )
        : await GoalsService().update(
            id: editing.id,
            name: name,
            value: value,
            savedValue: savedValue,
            deadlineDate: deadlineDate,
            completed: completed,
          );

    if (!mounted) return false;

    if (res.type == TypeResponse.success && res.response is Map) {
      final item = _GoalItem.fromMap(
        Map<String, dynamic>.from(res.response as Map),
      );
      setState(() {
        if (editing == null) {
          _goals.insert(0, item);
        } else {
          final idx = _goals.indexWhere((g) => g.id == editing.id);
          if (idx >= 0) _goals[idx] = item;
        }
      });
      await _persistCache();
      appState.finishSyncSuccess();
      return true;
    }

    appState.finishSyncCached();
    Alert.show(
      context,
      'Não foi possível salvar o objetivo no servidor.',
      type: TypeAlert.error,
    );
    return false;
  }

  Future<void> _toggleComplete(_GoalItem goal) async {
    final nextCompleted = !goal.completed;
    final nextSaved = nextCompleted ? goal.value : goal.savedValue;
    final appState = Provider.of<AppState>(context, listen: false);

    if (!appState.isLoggedIn) {
      setState(() {
        final idx = _goals.indexWhere((g) => g.id == goal.id);
        if (idx >= 0) {
          _goals[idx] = _GoalItem(
            id: goal.id,
            name: goal.name,
            value: goal.value,
            savedValue: nextSaved,
            deadlineDate: goal.deadlineDate,
            completed: nextCompleted,
          );
        }
      });
      await _persistCache();
      return;
    }

    appState.startSync();
    final res = await GoalsService().update(
      id: goal.id,
      completed: nextCompleted,
      savedValue: nextSaved,
    );
    if (!mounted) return;

    if (res.type == TypeResponse.success && res.response is Map) {
      final updated = _GoalItem.fromMap(
        Map<String, dynamic>.from(res.response as Map),
      );
      setState(() {
        final idx = _goals.indexWhere((g) => g.id == goal.id);
        if (idx >= 0) _goals[idx] = updated;
      });
      await _persistCache();
      appState.finishSyncSuccess();
    } else {
      appState.finishSyncCached();
      Alert.show(
        context,
        'Não foi possível atualizar o status do objetivo.',
        type: TypeAlert.error,
      );
    }
  }

  Future<void> _confirmDeleteGoal(_GoalItem goal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text(
          'Excluir objetivo',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        content: Text(
          'Deseja realmente excluir "${goal.name}"?',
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
      setState(() => _goals.removeWhere((g) => g.id == goal.id));
      await _persistCache();
      return;
    }

    appState.startSync();
    final res = await GoalsService().remove(goal.id);
    if (!mounted) return;

    if (res.type == TypeResponse.success) {
      setState(() => _goals.removeWhere((g) => g.id == goal.id));
      await _persistCache();
      appState.finishSyncSuccess();
    } else {
      appState.finishSyncCached();
      Alert.show(
        context,
        'Não foi possível excluir o objetivo agora.',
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
      title: 'Meus Objetivos',
      isLoading: _isLoading,
      loadingText: 'Carregando seus objetivos...',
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
                image: AssetImage('assets/images/banner-objetivos.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Meus objetivos',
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
                    'Adicione objetivos, metas ou projeções que você deseja alcançar e acompanhe quanto já guardou até atingir cada meta.',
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
                      Expanded(flex: 7, child: _buildGoalsCard(isMobile)),
                      const SizedBox(width: 24),
                      SizedBox(width: 350, child: _buildSummaryPanel()),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildGoalsCard(isMobile),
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
            'Modo visitante: seus objetivos ficam salvos neste aparelho. Entre para sincronizar na nuvem.',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.whiteSmoke,
            ),
          ),
          TextButton(
            onPressed: () => context.go('/auth/login'),
            style: TextButton.styleFrom(foregroundColor: AppColors.yellowGold),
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

  Widget _buildGoalsCard(bool isMobile) {
    final visible = _filteredGoals;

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
                'Meus objetivos',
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
                    onPressed: () => _openGoalModal(),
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
              onChanged: (v) => setState(() => _searchTerm = v),
              decoration: InputDecoration(
                hintText: 'Filtrar objetivo pelo nome...',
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
          LayoutBuilder(
            builder: (context, constraints) {
              final double tableWidth = math.max(constraints.maxWidth, 560.0);
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: tableWidth,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: Text(
                                'Nome',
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
                                'Valor estimado',
                                textAlign: TextAlign.right,
                                style: GoogleFonts.poppins(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.whiteSmoke,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                'Prazo estimado',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.whiteSmoke,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 126,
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
                          padding: const EdgeInsets.symmetric(
                            vertical: 38,
                            horizontal: 16,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.whiteSmoke,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.flag_outlined,
                                size: 40,
                                color: AppColors.primary.withOpacity(0.45),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _searchTerm.isEmpty
                                    ? 'No momento não há objetivos adicionados'
                                    : 'Nenhum objetivo encontrado para "$_searchTerm"',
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
                          separatorBuilder: (_, __) => const Divider(
                            height: 1,
                            color: AppColors.whiteSmoke,
                          ),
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
                                    flex: 4,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.name,
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primary,
                                            decoration: item.completed
                                                ? TextDecoration.lineThrough
                                                : null,
                                          ),
                                        ),
                                        Text(
                                          item.completed
                                              ? 'Concluído'
                                              : 'Guardado: ${_brl.format(item.savedValue)}',
                                          style: GoogleFonts.poppins(
                                            fontSize: 11.5,
                                            color: item.completed
                                                ? AppColors.success
                                                : Colors.black54,
                                            fontWeight: item.completed
                                                ? FontWeight.w600
                                                : FontWeight.w400,
                                          ),
                                        ),
                                      ],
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
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      item.deadlineDate.isEmpty
                                          ? '—'
                                          : item.deadlineDate,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.poppins(
                                        fontSize: 13.5,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 126,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        IconButton(
                                          tooltip: item.completed
                                              ? 'Reabrir objetivo'
                                              : 'Concluir objetivo',
                                          visualDensity: VisualDensity.compact,
                                          icon: Icon(
                                            item.completed
                                                ? Icons.check_circle
                                                : Icons.check_circle_outline,
                                            size: 20,
                                            color: item.completed
                                                ? AppColors.success
                                                : Colors.black54,
                                          ),
                                          onPressed: () =>
                                              _toggleComplete(item),
                                        ),
                                        IconButton(
                                          tooltip: 'Editar objetivo',
                                          visualDensity: VisualDensity.compact,
                                          icon: const Icon(
                                            Icons.edit_outlined,
                                            size: 20,
                                            color: AppColors.primary,
                                          ),
                                          onPressed: () =>
                                              _openGoalModal(editing: item),
                                        ),
                                        IconButton(
                                          tooltip: 'Excluir objetivo',
                                          visualDensity: VisualDensity.compact,
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            size: 20,
                                            color: AppColors.danger,
                                          ),
                                          onPressed: () =>
                                              _confirmDeleteGoal(item),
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
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryPanel() {
    final double progress = _totalExpected > 0
        ? (_totalSaved / _totalExpected).clamp(0.0, 1.0)
        : 0.0;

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
          _metricBlock(
            'TOTAL GUARDADO',
            _brl.format(_totalSaved),
            AppColors.success,
          ),
          const Divider(height: 26),
          _metricBlock(
            'TOTAL ESPERADO',
            _brl.format(_totalExpected),
            AppColors.primary,
          ),
          const Divider(height: 26),
          _metricBlock(
            'TOTAL FALTANTE',
            _brl.format(_totalMissing),
            _totalMissing == 0 ? AppColors.success : AppColors.yellowGold,
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progresso geral',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${(progress * 100).toStringAsFixed(0)}%',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppColors.whiteSmoke,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.yellowGold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricBlock(String label, String value, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 23,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
