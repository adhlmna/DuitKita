import 'package:flutter/material.dart';
import 'transaction_data.dart'; // Mengambil sumber data realtime

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  // Pengeluaran kategori tambahan yang dicatat langsung dari layar Anggaran
  final ValueNotifier<List<CategoryManualExpense>> _manualExpensesNotifier =
      ValueNotifier<List<CategoryManualExpense>>(
        const <CategoryManualExpense>[],
      );

  // Daftar kategori anggaran beserta batas maksimal (maxAmount)
  final List<CategoryBudgetModel> _categoryBudgets = [
    CategoryBudgetModel(
      categoryName: 'Makanan & Minuman',
      maxAmount: 1200000,
      icon: Icons.fastfood_rounded,
      color: const Color(0xFFEF4444),
    ),
    CategoryBudgetModel(
      categoryName: 'Transportasi',
      maxAmount: 500000,
      icon: Icons.directions_bike_rounded,
      color: const Color(0xFF3B82F6),
    ),
    CategoryBudgetModel(
      categoryName: 'Servis Kendaraan',
      maxAmount: 400000,
      icon: Icons.build_rounded,
      color: const Color(0xFFF59E0B),
    ),
    CategoryBudgetModel(
      categoryName: 'Belanja',
      maxAmount: 1000000,
      icon: Icons.shopping_bag_rounded,
      color: const Color(0xFF10B981),
    ),
    CategoryBudgetModel(
      categoryName: 'Hiburan',
      maxAmount: 300000,
      icon: Icons.sports_esports_rounded,
      color: const Color(0xFF8B5CF6),
    ),
  ];

  @override
  void dispose() {
    _manualExpensesNotifier.dispose();
    super.dispose();
  }

  String _formatCurrency(double amount) {
    return amount
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  double _parseNominal(String rawText) {
    final digitsOnly = rawText.replaceAll(RegExp(r'[^0-9]'), '');
    return double.tryParse(digitsOnly) ?? 0;
  }

  void _openEditLimitSheet(int index) {
    final target = _categoryBudgets[index];
    final controller = TextEditingController(
      text: target.maxAmount.toStringAsFixed(0),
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
                'Atur Batas • ${target.categoryName}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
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
                    final parsed = _parseNominal(controller.text);
                    if (parsed <= 0) return;
                    setState(() {
                      _categoryBudgets[index] = CategoryBudgetModel(
                        categoryName: target.categoryName,
                        maxAmount: parsed,
                        icon: target.icon,
                        color: target.color,
                      );
                    });
                    Navigator.pop(sheetContext);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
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

  void _openAddExpenseForCategory(CategoryBudgetModel categoryBudget) {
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
                'Catat Pengeluaran • ${categoryBudget.categoryName}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Nominal terpakai dan persentase kategori akan bertambah secara real-time.',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Nominal (Rp)',
                  hintText: 'Contoh: 50000',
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
                  hintText: categoryBudget.categoryName,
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

                    final cleanNote = noteController.text.trim().isEmpty
                        ? categoryBudget.categoryName
                        : noteController.text.trim();

                    _manualExpensesNotifier.value = [
                      CategoryManualExpense(
                        categoryName: categoryBudget.categoryName,
                        amount: nominal,
                        note: cleanNote,
                      ),
                      ..._manualExpensesNotifier.value,
                    ];

                    Navigator.pop(sheetContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Pengeluaran Rp ${_formatCurrency(nominal)} dicatat ke ${categoryBudget.categoryName}',
                        ),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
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
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Anggaran & Kategori',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: SafeArea(
        child: ValueListenableBuilder<List<TransactionItem>>(
          valueListenable: TransactionData.transactionsNotifier,
          builder: (context, transactions, child) {
            return ValueListenableBuilder<List<CategoryManualExpense>>(
              valueListenable: _manualExpensesNotifier,
              builder: (context, manualExpenses, _) {
                final double manualTotal = manualExpenses.fold<double>(
                  0.0,
                  (sum, item) => sum + item.amount,
                );

                // Hitung total pengeluaran keseluruhan secara realtime
                final double totalSpent =
                    transactions
                        .where((tx) => !tx.isIncome)
                        .fold<double>(0.0, (sum, item) => sum + item.amount) +
                    manualTotal;

                // Total batas anggaran dari semua kategori
                final double totalMaxBudget = _categoryBudgets.fold<double>(
                  0.0,
                  (sum, item) => sum + item.maxAmount,
                );

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Kartu Ringkasan Anggaran Total Realtime
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0F766E), Color(0xFF10B981)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF0F766E,
                            ).withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Pengeluaran Kategori',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Rp ${_formatCurrency(totalSpent)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Dari total batas anggaran Rp ${_formatCurrency(totalMaxBudget)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    const Text(
                      'Batas Kategori Anggaran',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // List Kategori yang dihitung secara Realtime dari transaksi pengeluaran
                    ...List.generate(_categoryBudgets.length, (index) {
                      final categoryBudget = _categoryBudgets[index];

                      final double txSpentForCategory = transactions
                          .where(
                            (tx) =>
                                !tx.isIncome &&
                                tx.category.toLowerCase() ==
                                    categoryBudget.categoryName.toLowerCase(),
                          )
                          .fold<double>(0.0, (sum, item) => sum + item.amount);

                      final double manualSpentForCategory = manualExpenses
                          .where(
                            (m) =>
                                m.categoryName.toLowerCase() ==
                                categoryBudget.categoryName.toLowerCase(),
                          )
                          .fold<double>(0.0, (sum, item) => sum + item.amount);

                      final double spentForCategory =
                          txSpentForCategory + manualSpentForCategory;

                      final double rawRatio = categoryBudget.maxAmount > 0
                          ? spentForCategory / categoryBudget.maxAmount
                          : 0.0;
                      final double progress = rawRatio
                          .clamp(0.0, 1.0)
                          .toDouble();
                      final int percent = (rawRatio * 100).round();
                      final bool isExceeded =
                          spentForCategory > categoryBudget.maxAmount;
                      final Color activeColor = isExceeded
                          ? const Color(0xFFDC2626)
                          : categoryBudget.color;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isExceeded
                                ? const Color(0xFFFECACA)
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: categoryBudget.color
                                              .withValues(alpha: 0.15),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          categoryBudget.icon,
                                          color: categoryBudget.color,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          categoryBudget.categoryName,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF1E293B),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => _openAddExpenseForCategory(
                                    categoryBudget,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                  tooltip: 'Catat Pengeluaran',
                                  icon: const Icon(
                                    Icons.add_circle_outline_rounded,
                                    size: 20,
                                    color: Color(0xFF0F766E),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => _openEditLimitSheet(index),
                                  visualDensity: VisualDensity.compact,
                                  tooltip: 'Edit Batas',
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 19,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                                Text(
                                  '$percent%',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: activeColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            LinearProgressIndicator(
                              value: progress,
                              backgroundColor: const Color(0xFFF1F5F9),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                activeColor,
                              ),
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Terpakai: Rp ${_formatCurrency(spentForCategory)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                                Text(
                                  'Maks: Rp ${_formatCurrency(categoryBudget.maxAmount)}',
                                  style: const TextStyle(
                                    fontSize: 12,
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
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class CategoryBudgetModel {
  final String categoryName;
  final double maxAmount;
  final IconData icon;
  final Color color;

  CategoryBudgetModel({
    required this.categoryName,
    required this.maxAmount,
    required this.icon,
    required this.color,
  });
}

class CategoryManualExpense {
  final String categoryName;
  final double amount;
  final String note;

  const CategoryManualExpense({
    required this.categoryName,
    required this.amount,
    required this.note,
  });
}
