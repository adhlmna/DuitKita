import 'package:flutter/material.dart';
import 'budget_screen.dart';
import 'profile_screen.dart';
import 'report_screen.dart';
import 'savings_target_data.dart';
import 'savings_target_screen.dart';

enum DuitKitaTransactionType { income, expense, transfer }

class DuitKitaTransactionItem {
  final String id;
  final String title;
  final String category;
  final double amount;
  final DuitKitaTransactionType type;
  final DateTime createdAt;

  const DuitKitaTransactionItem({
    required this.id,
    required this.title,
    this.category = 'Umum',
    required this.amount,
    required this.type,
    required this.createdAt,
  });
}

class DuitKitaBudgetCategory {
  final String id;
  final String name;
  final double spent;
  final double limit;
  final IconData icon;
  final Color accentColor;
  final Color badgeBgColor;

  const DuitKitaBudgetCategory({
    required this.id,
    required this.name,
    required this.spent,
    required this.limit,
    required this.icon,
    required this.accentColor,
    required this.badgeBgColor,
  });

  double get ratio {
    if (limit <= 0) return 0;
    return (spent / limit).clamp(0.0, 1.0).toDouble();
  }

  int get percentage {
    if (limit <= 0) return 0;
    return ((spent / limit) * 100).round();
  }

  DuitKitaBudgetCategory copyWith({
    String? id,
    String? name,
    double? spent,
    double? limit,
    IconData? icon,
    Color? accentColor,
    Color? badgeBgColor,
  }) {
    return DuitKitaBudgetCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      spent: spent ?? this.spent,
      limit: limit ?? this.limit,
      icon: icon ?? this.icon,
      accentColor: accentColor ?? this.accentColor,
      badgeBgColor: badgeBgColor ?? this.badgeBgColor,
    );
  }
}

class RealtimeFinanceSnapshot {
  final double balance;
  final double income;
  final double expense;
  final List<double> weeklyBars;

  const RealtimeFinanceSnapshot({
    required this.balance,
    required this.income,
    required this.expense,
    required this.weeklyBars,
  });

  RealtimeFinanceSnapshot copyWith({
    double? balance,
    double? income,
    double? expense,
    List<double>? weeklyBars,
  }) {
    return RealtimeFinanceSnapshot(
      balance: balance ?? this.balance,
      income: income ?? this.income,
      expense: expense ?? this.expense,
      weeklyBars: weeklyBars ?? this.weeklyBars,
    );
  }
}

class DuitKitaFinanceStore {
  DuitKitaFinanceStore._();

  static final ValueNotifier<RealtimeFinanceSnapshot> financeNotifier =
      ValueNotifier<RealtimeFinanceSnapshot>(
        const RealtimeFinanceSnapshot(
          balance: 0,
          income: 0,
          expense: 0,
          weeklyBars: [0.08, 0.08, 0.08, 0.08, 0.08, 0.08, 0.08],
        ),
      );

  static final ValueNotifier<List<DuitKitaTransactionItem>>
  transactionsNotifier = ValueNotifier<List<DuitKitaTransactionItem>>(
    const <DuitKitaTransactionItem>[],
  );

  static final ValueNotifier<List<DuitKitaBudgetCategory>> budgetsNotifier =
      ValueNotifier<List<DuitKitaBudgetCategory>>(
        const <DuitKitaBudgetCategory>[
          DuitKitaBudgetCategory(
            id: 'food',
            name: 'Makanan & Minuman',
            spent: 0,
            limit: 1200000,
            icon: Icons.fastfood_rounded,
            accentColor: Color(0xFFEF4444),
            badgeBgColor: Color(0xFFFEE2E2),
          ),
          DuitKitaBudgetCategory(
            id: 'transport',
            name: 'Transportasi',
            spent: 0,
            limit: 500000,
            icon: Icons.directions_bike_rounded,
            accentColor: Color(0xFF3B82F6),
            badgeBgColor: Color(0xFFDBEAFE),
          ),
          DuitKitaBudgetCategory(
            id: 'vehicle',
            name: 'Servis Kendaraan',
            spent: 0,
            limit: 700000,
            icon: Icons.build_rounded,
            accentColor: Color(0xFFF59E0B),
            badgeBgColor: Color(0xFFFEF3C7),
          ),
          DuitKitaBudgetCategory(
            id: 'daily',
            name: 'Kebutuhan Harian',
            spent: 0,
            limit: 1000000,
            icon: Icons.shopping_bag_rounded,
            accentColor: Color(0xFF0B6E4F),
            badgeBgColor: Color(0xFFD1FAE5),
          ),
        ],
      );

  static String formatCurrency(double amount) {
    return amount
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  static void _bumpLastBar(double amount) {
    final current = financeNotifier.value;
    final updatedBars = List<double>.from(current.weeklyBars);
    updatedBars[updatedBars.length - 1] =
        ((updatedBars.last + (amount / 2000000)).clamp(0.18, 1.0)).toDouble();
    financeNotifier.value = current.copyWith(weeklyBars: updatedBars);
  }

  static void _prependTransaction(DuitKitaTransactionItem item) {
    transactionsNotifier.value = [item, ...transactionsNotifier.value];
  }

  static String _resolveCategoryId(String? categoryOrNote) {
    final raw = (categoryOrNote ?? '').toLowerCase();
    if (raw.contains('makan') ||
        raw.contains('minum') ||
        raw.contains('kopi') ||
        raw.contains('semur')) {
      return 'food';
    }
    if (raw.contains('trans') ||
        raw.contains('bensin') ||
        raw.contains('ojek') ||
        raw.contains('tol')) {
      return 'transport';
    }
    if (raw.contains('servis') ||
        raw.contains('bengkel') ||
        raw.contains('oli') ||
        raw.contains('cvt') ||
        raw.contains('vario')) {
      return 'vehicle';
    }
    return 'daily';
  }

  static void _adjustCategorySpent(String categoryId, double delta) {
    final list = List<DuitKitaBudgetCategory>.from(budgetsNotifier.value);
    final idx = list.indexWhere((c) => c.id == categoryId);
    if (idx == -1) return;

    final target = list[idx];
    list[idx] = target.copyWith(
      spent: (target.spent + delta).clamp(0.0, double.infinity).toDouble(),
    );
    budgetsNotifier.value = list;
  }

  static void updateCategoryLimit(String categoryId, double newLimit) {
    if (newLimit < 0) return;
    final list = List<DuitKitaBudgetCategory>.from(budgetsNotifier.value);
    final idx = list.indexWhere((c) => c.id == categoryId);
    if (idx == -1) return;

    list[idx] = list[idx].copyWith(limit: newLimit);
    budgetsNotifier.value = list;
  }

  static void addIncome(double amount, {String? note, String? category}) {
    if (amount <= 0) return;
    final current = financeNotifier.value;
    financeNotifier.value = current.copyWith(
      balance: current.balance + amount,
      income: current.income + amount,
    );
    _bumpLastBar(amount);

    final cleanNote = (note ?? '').trim();
    _prependTransaction(
      DuitKitaTransactionItem(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: cleanNote.isEmpty ? 'Pemasukan' : cleanNote,
        category: (category ?? '').trim().isEmpty
            ? 'Pemasukan'
            : category!.trim(),
        amount: amount,
        type: DuitKitaTransactionType.income,
        createdAt: DateTime.now(),
      ),
    );
  }

  static void addExpense(double amount, {String? note, String? category}) {
    if (amount <= 0) return;
    final current = financeNotifier.value;
    financeNotifier.value = current.copyWith(
      balance: (current.balance - amount).clamp(0, double.infinity),
      expense: current.expense + amount,
    );
    _bumpLastBar(amount);

    final cleanNote = (note ?? '').trim();
    final cleanCategory = (category ?? '').trim();
    final catId = _resolveCategoryId(
      cleanCategory.isNotEmpty ? cleanCategory : cleanNote,
    );
    _adjustCategorySpent(catId, amount);

    final resolvedLabel = cleanCategory.isNotEmpty
        ? cleanCategory
        : budgetsNotifier.value
              .firstWhere(
                (c) => c.id == catId,
                orElse: () => budgetsNotifier.value.first,
              )
              .name;

    _prependTransaction(
      DuitKitaTransactionItem(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: cleanNote.isEmpty ? resolvedLabel : cleanNote,
        category: resolvedLabel,
        amount: amount,
        type: DuitKitaTransactionType.expense,
        createdAt: DateTime.now(),
      ),
    );
  }

  static void transferToSavingsTarget({
    required SavingsTargetItem target,
    required double amount,
    bool deductFromBalance = true,
  }) {
    if (amount <= 0) return;

    final currentTargets = List<SavingsTargetItem>.from(
      SavingsTargetData.targetsNotifier.value,
    );
    final idx = currentTargets.indexWhere(
      (t) => identical(t, target) || t.title == target.title,
    );

    if (idx != -1) {
      final existing = currentTargets[idx];
      currentTargets[idx] = SavingsTargetItem(
        title: existing.title,
        currentAmount: existing.currentAmount + amount,
        targetAmount: existing.targetAmount,
        icon: existing.icon,
      );
      SavingsTargetData.targetsNotifier.value = currentTargets;
    }

    if (deductFromBalance) {
      final currentFinance = financeNotifier.value;
      financeNotifier.value = currentFinance.copyWith(
        balance: (currentFinance.balance - amount).clamp(0, double.infinity),
        expense: currentFinance.expense + amount,
      );
      _bumpLastBar(amount);
      _adjustCategorySpent('daily', amount);
    }

    _prependTransaction(
      DuitKitaTransactionItem(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: 'Target Tabungan • ${target.title}',
        category: 'Tabungan',
        amount: amount,
        type: DuitKitaTransactionType.transfer,
        createdAt: DateTime.now(),
      ),
    );
  }

  static void deleteTransaction(String id) {
    final list = List<DuitKitaTransactionItem>.from(transactionsNotifier.value);
    final idx = list.indexWhere((t) => t.id == id);
    if (idx == -1) return;

    final removed = list.removeAt(idx);
    transactionsNotifier.value = list;

    final current = financeNotifier.value;
    if (removed.type == DuitKitaTransactionType.income) {
      financeNotifier.value = current.copyWith(
        income: (current.income - removed.amount).clamp(0, double.infinity),
        balance: (current.balance - removed.amount).clamp(0, double.infinity),
      );
    } else {
      financeNotifier.value = current.copyWith(
        expense: (current.expense - removed.amount).clamp(0, double.infinity),
        balance: current.balance + removed.amount,
      );
      final catId = _resolveCategoryId('${removed.category} ${removed.title}');
      _adjustCategorySpent(catId, -removed.amount);
    }
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  bool _hideBalance = false;

  double _parseNominal(String rawText) {
    final digitsOnly = rawText.replaceAll(RegExp(r'[^0-9]'), '');
    return double.tryParse(digitsOnly) ?? 0;
  }

  void _openTransactionModal({required bool isIncome}) {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    String selectedCategory = isIncome ? 'Gaji' : 'Makanan & Minuman';

    final categories = isIncome
        ? const ['Gaji', 'Freelance', 'Bonus', 'Penjualan']
        : const [
            'Makanan & Minuman',
            'Transportasi',
            'Servis Kendaraan',
            'Kebutuhan Harian',
          ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isIncome ? 'Tambah Pemasukan' : 'Tambah Pengeluaran',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isIncome
                        ? 'Saldo, ringkasan, dan daftar transaksi akan terupdate real-time.'
                        : 'Saldo, anggaran kategori, dan transaksi akan terupdate real-time.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: categories.map((cat) {
                      final active = selectedCategory == cat;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: active,
                        selectedColor: isIncome
                            ? const Color(0xFFDCFCE7)
                            : const Color(0xFFFEE2E2),
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: active
                              ? (isIncome
                                    ? const Color(0xFF15803D)
                                    : const Color(0xFFDC2626))
                              : const Color(0xFF475569),
                        ),
                        onSelected: (_) {
                          setModalState(() {
                            selectedCategory = cat;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: 'Nominal (Rp)',
                      hintText: 'Contoh: 150000',
                      prefixText: 'Rp ',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteController,
                    decoration: InputDecoration(
                      labelText: 'Catatan (opsional)',
                      hintText: isIncome
                          ? 'Gaji / Freelance / Bonus'
                          : 'Makan / Bensin / Servis',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        final nominal = _parseNominal(amountController.text);
                        if (nominal <= 0) return;

                        if (isIncome) {
                          DuitKitaFinanceStore.addIncome(
                            nominal,
                            note: noteController.text,
                            category: selectedCategory,
                          );
                        } else {
                          DuitKitaFinanceStore.addExpense(
                            nominal,
                            note: noteController.text,
                            category: selectedCategory,
                          );
                        }

                        Navigator.pop(sheetContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isIncome
                                  ? 'Pemasukan Rp ${DuitKitaFinanceStore.formatCurrency(nominal)} ditambahkan'
                                  : 'Pengeluaran Rp ${DuitKitaFinanceStore.formatCurrency(nominal)} dicatat ke $selectedCategory',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isIncome
                            ? const Color(0xFF0B6E4F)
                            : const Color(0xFFDC2626),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        isIncome ? 'Simpan Pemasukan' : 'Simpan Pengeluaran',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openSavingsTargetPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SavingsTargetScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: _buildCurrentTab(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF0B6E4F),
        unselectedItemColor: const Color(0xFF94A3B8),
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_rounded),
            label: 'Transaksi',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart_rounded),
            label: 'Anggaran',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_rounded),
            label: 'Laporan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentTab() {
    switch (_currentIndex) {
      case 0:
        return _buildHomeContent();
      case 1:
        return DuitKitaTransactionTabContent(
          onAddIncome: () => _openTransactionModal(isIncome: true),
          onAddExpense: () => _openTransactionModal(isIncome: false),
        );
      case 2:
        return const DuitKitaBudgetTabContent();
      case 3:
        return const ReportScreen();
      case 4:
        return const ProfileScreen();
      default:
        return _buildHomeContent();
    }
  }

  Widget _buildHomeContent() {
    return ValueListenableBuilder<RealtimeFinanceSnapshot>(
      valueListenable: DuitKitaFinanceStore.financeNotifier,
      builder: (context, finance, _) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 48, 20, 74),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF065F46),
                          Color(0xFF0B6E4F),
                          Color(0xFF15803D),
                        ],
                      ),
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(28),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Halo, Yusar 👋',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Semoga harimu menyenangkan!',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFFD1FAE5),
                              ),
                            ),
                          ],
                        ),
                        InkWell(
                          onTap: () => setState(() => _currentIndex = 4),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.person_rounded,
                              color: Color(0xFF0B6E4F),
                              size: 22,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: -44,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Saldo Saat ini',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    const TextSpan(
                                      text: 'Rp ',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF0B6E4F),
                                      ),
                                    ),
                                    TextSpan(
                                      text: _hideBalance
                                          ? '••••••••'
                                          : DuitKitaFinanceStore.formatCurrency(
                                              finance.balance,
                                            ),
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _hideBalance = !_hideBalance;
                              });
                            },
                            icon: Icon(
                              _hideBalance
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 60),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _QuickActionButton(
                      icon: Icons.add_circle_rounded,
                      iconColor: const Color(0xFF16A34A),
                      circleColor: const Color(0xFFDCFCE7),
                      label: 'Tambah\nPemasukan',
                      onTap: () => _openTransactionModal(isIncome: true),
                    ),
                    _QuickActionButton(
                      icon: Icons.remove_circle_rounded,
                      iconColor: const Color(0xFFEF4444),
                      circleColor: const Color(0xFFFEE2E2),
                      label: 'Tambah\nPengeluaran',
                      onTap: () => _openTransactionModal(isIncome: false),
                    ),
                    _QuickActionButton(
                      icon: Icons.track_changes_rounded,
                      iconColor: const Color(0xFF0284C7),
                      circleColor: const Color(0xFFE0F2FE),
                      label: 'Target\nTabungan',
                      onTap: _openSavingsTargetPage,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ringkasan',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryStatCard(
                            icon: Icons.arrow_downward_rounded,
                            iconBg: const Color(0xFF22C55E),
                            title: 'Pemasukan',
                            value:
                                'Rp ${DuitKitaFinanceStore.formatCurrency(finance.income)}',
                            valueColor: const Color(0xFF15803D),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SummaryStatCard(
                            icon: Icons.arrow_upward_rounded,
                            iconBg: const Color(0xFFEF4444),
                            title: 'Pengeluaran',
                            value:
                                'Rp ${DuitKitaFinanceStore.formatCurrency(finance.expense)}',
                            valueColor: const Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  height: 92,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(finance.weeklyBars.length, (index) {
                      final ratio = finance.weeklyBars[index];
                      final barColor = index % 2 == 0
                          ? const Color(0xFF4ADE80)
                          : const Color(0xFF15803D);
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: 24,
                        height: (56 * ratio).clamp(8, 56).toDouble(),
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      );
                    }),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Target Tabungan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    TextButton(
                      onPressed: _openSavingsTargetPage,
                      child: const Text(
                        'Kelola Target',
                        style: TextStyle(
                          color: Color(0xFF0F766E),
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ValueListenableBuilder<List<SavingsTargetItem>>(
                  valueListenable: SavingsTargetData.targetsNotifier,
                  builder: (context, targetsList, _) {
                    if (targetsList.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'Belum ada target tabungan aktif',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Buat target tabungan untuk memantau progresnya di sini.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton.icon(
                              onPressed: _openSavingsTargetPage,
                              icon: const Icon(
                                Icons.add,
                                color: Colors.white,
                                size: 18,
                              ),
                              label: const Text(
                                'Tambah Target',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0F766E),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return Column(
                      children: targetsList.map((item) {
                        final double progress = item.progress;
                        final int percent = item.percentage.toInt();

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFF0F766E,
                                      ).withValues(alpha: 0.12),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      item.icon,
                                      color: const Color(0xFF0F766E),
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF1E293B),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Rp ${DuitKitaFinanceStore.formatCurrency(item.currentAmount)} / Rp ${DuitKitaFinanceStore.formatCurrency(item.targetAmount)}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '$percent%',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0F766E),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  backgroundColor: const Color(0xFFE2E8F0),
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        Color(0xFF0F766E),
                                      ),
                                  minHeight: 8,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

class DuitKitaBudgetTabContent extends StatelessWidget {
  const DuitKitaBudgetTabContent({super.key});

  double _parseNominal(String rawText) {
    final digitsOnly = rawText.replaceAll(RegExp(r'[^0-9]'), '');
    return double.tryParse(digitsOnly) ?? 0;
  }

  void _showEditLimitSheet(
    BuildContext context,
    DuitKitaBudgetCategory category,
  ) {
    final controller = TextEditingController(
      text: category.limit.toStringAsFixed(0),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Atur Batas • ${category.name}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Total batas anggaran dan persentase kategori akan terupdate real-time.',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Batas Maksimal (Rp)',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    final newLimit = _parseNominal(controller.text);
                    DuitKitaFinanceStore.updateCategoryLimit(
                      category.id,
                      newLimit,
                    );
                    Navigator.pop(sheetContext);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0B6E4F),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Simpan Batas',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCategoryExpenseSheet(
    BuildContext context,
    DuitKitaBudgetCategory category,
  ) {
    final amountController = TextEditingController();
    final noteController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Catat Pengeluaran • ${category.name}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Nominal (Rp)',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteController,
                decoration: InputDecoration(
                  labelText: 'Catatan (opsional)',
                  hintText: category.name,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    final nominal = _parseNominal(amountController.text);
                    if (nominal <= 0) return;
                    DuitKitaFinanceStore.addExpense(
                      nominal,
                      note: noteController.text,
                      category: category.name,
                    );
                    Navigator.pop(sheetContext);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0B6E4F),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Simpan Pengeluaran',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ValueListenableBuilder<List<DuitKitaBudgetCategory>>(
        valueListenable: DuitKitaFinanceStore.budgetsNotifier,
        builder: (context, categories, _) {
          final double totalSpent = categories.fold<double>(
            0,
            (sum, item) => sum + item.spent,
          );
          final double totalLimit = categories.fold<double>(
            0,
            (sum, item) => sum + item.limit,
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Anggaran & Kategori',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF0B6E4F), Color(0xFF10B981)],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0B6E4F).withValues(alpha: 0.2),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Pengeluaran Kategori',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFFD1FAE5),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Rp ${DuitKitaFinanceStore.formatCurrency(totalSpent)}',
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Dari total batas anggaran Rp ${DuitKitaFinanceStore.formatCurrency(totalLimit)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Batas Kategori Anggaran',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 14),
                ...categories.map((cat) {
                  final bool isOver = cat.spent > cat.limit && cat.limit > 0;
                  final Color activeBarColor = isOver
                      ? const Color(0xFFDC2626)
                      : cat.accentColor;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: cat.badgeBgColor,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                cat.icon,
                                color: cat.accentColor,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                cat.name,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () =>
                                  _showCategoryExpenseSheet(context, cat),
                              borderRadius: BorderRadius.circular(8),
                              child: const Padding(
                                padding: EdgeInsets.all(4),
                                child: Icon(
                                  Icons.add_circle_outline_rounded,
                                  size: 20,
                                  color: Color(0xFF0B6E4F),
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            InkWell(
                              onTap: () => _showEditLimitSheet(context, cat),
                              borderRadius: BorderRadius.circular(8),
                              child: const Padding(
                                padding: EdgeInsets.all(4),
                                child: Icon(
                                  Icons.edit_outlined,
                                  size: 19,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${cat.percentage}%',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: activeBarColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: cat.ratio,
                            minHeight: 8,
                            backgroundColor: const Color(0xFFF1F5F9),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              activeBarColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Terpakai: Rp ${DuitKitaFinanceStore.formatCurrency(cat.spent)}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF64748B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              'Maks: Rp ${DuitKitaFinanceStore.formatCurrency(cat.limit)}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF64748B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}

class DuitKitaTransactionTabContent extends StatefulWidget {
  final VoidCallback onAddIncome;
  final VoidCallback onAddExpense;

  const DuitKitaTransactionTabContent({
    super.key,
    required this.onAddIncome,
    required this.onAddExpense,
  });

  @override
  State<DuitKitaTransactionTabContent> createState() =>
      _DuitKitaTransactionTabContentState();
}

class _DuitKitaTransactionTabContentState
    extends State<DuitKitaTransactionTabContent> {
  int _selectedFilter = 0;

  String _formatDateTime(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$day/$month/${dt.year} • $hour:$minute';
  }

  List<DuitKitaTransactionItem> _applyFilter(
    List<DuitKitaTransactionItem> items,
  ) {
    if (_selectedFilter == 1) {
      return items
          .where((e) => e.type == DuitKitaTransactionType.income)
          .toList();
    }
    if (_selectedFilter == 2) {
      return items
          .where(
            (e) =>
                e.type == DuitKitaTransactionType.expense ||
                e.type == DuitKitaTransactionType.transfer,
          )
          .toList();
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daftar Transaksi',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: widget.onAddIncome,
                      tooltip: 'Tambah Pemasukan',
                      icon: const Icon(
                        Icons.add_circle_outline_rounded,
                        color: Color(0xFF0B6E4F),
                      ),
                    ),
                    IconButton(
                      onPressed: widget.onAddExpense,
                      tooltip: 'Tambah Pengeluaran',
                      icon: const Icon(
                        Icons.remove_circle_outline_rounded,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _FilterPill(
                  label: 'Semua',
                  selected: _selectedFilter == 0,
                  onTap: () => setState(() => _selectedFilter = 0),
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  label: 'Pemasukan',
                  selected: _selectedFilter == 1,
                  onTap: () => setState(() => _selectedFilter = 1),
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  label: 'Pengeluaran',
                  selected: _selectedFilter == 2,
                  onTap: () => setState(() => _selectedFilter = 2),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ValueListenableBuilder<List<DuitKitaTransactionItem>>(
              valueListenable: DuitKitaFinanceStore.transactionsNotifier,
              builder: (context, allItems, _) {
                final filtered = _applyFilter(allItems);
                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 64,
                          color: Color(0xFF94A3B8),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Belum ada transaksi',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    final bool isIncome =
                        item.type == DuitKitaTransactionType.income;
                    final bool isTransfer =
                        item.type == DuitKitaTransactionType.transfer;

                    final Color badgeBg = isIncome
                        ? const Color(0xFFDCFCE7)
                        : isTransfer
                        ? const Color(0xFFE0F2FE)
                        : const Color(0xFFFEE2E2);
                    final Color badgeFg = isIncome
                        ? const Color(0xFF15803D)
                        : isTransfer
                        ? const Color(0xFF0284C7)
                        : const Color(0xFFDC2626);
                    final IconData iconData = isIncome
                        ? Icons.arrow_downward_rounded
                        : isTransfer
                        ? Icons.track_changes_rounded
                        : Icons.arrow_upward_rounded;
                    final String prefix = isIncome ? '+' : '-';

                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: badgeBg,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(iconData, color: badgeFg, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${item.category} • ${_formatDateTime(item.createdAt)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '$prefix Rp ${DuitKitaFinanceStore.formatCurrency(item.amount)}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: isIncome
                                  ? const Color(0xFF15803D)
                                  : const Color(0xFFDC2626),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            onPressed: () =>
                                DuitKitaFinanceStore.deleteTransaction(item.id),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF0B6E4F) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color circleColor;
  final String label;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.iconColor,
    required this.circleColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 96,
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: circleColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 30),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String title;
  final String value;
  final Color valueColor;

  const _SummaryStatCard({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 13),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF475569),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
