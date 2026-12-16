import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'savings_target_data.dart';
import 'transaction_data.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  // 0: Bulanan, 1: Kategori, 2: Tahunan
  int _selectedMode = 0;

  String _formatCurrency(double amount) {
    return amount
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  double _readDoubleProp(dynamic obj, List<String> keys) {
    if (obj == null) return 0;
    for (final k in keys) {
      try {
        final val = _propByKey(obj, k);
        if (val is num) return val.toDouble();
        if (val is String) {
          final cleaned = val.replaceAll(RegExp(r'[^0-9.-]'), '');
          final parsed = double.tryParse(cleaned);
          if (parsed != null) return parsed;
        }
      } catch (_) {}
    }
    return 0;
  }

  String _readStringProp(dynamic obj, List<String> keys, String fallback) {
    if (obj == null) return fallback;
    for (final k in keys) {
      try {
        final val = _propByKey(obj, k);
        if (val is String && val.trim().isNotEmpty) {
          return val.trim();
        }
      } catch (_) {}
    }
    return fallback;
  }

  bool _readIsIncome(dynamic tx) {
    if (tx == null) return false;
    try {
      final v = _propByKey(tx, 'isIncome');
      if (v is bool) return v;
    } catch (_) {}
    try {
      final t = _propByKey(tx, 'type');
      final text = t.toString().toLowerCase();
      if (text.contains('income')) return true;
      if (text.contains('expense') || text.contains('transfer')) return false;
    } catch (_) {}
    return false;
  }

  dynamic _propByKey(dynamic obj, String key) {
    switch (key) {
      case 'amount':
        return obj.amount;
      case 'nominal':
        return obj.nominal;
      case 'category':
        return obj.category;
      case 'categoryName':
        return obj.categoryName;
      case 'title':
        return obj.title;
      case 'spent':
        return obj.spent;
      case 'currentAmount':
        return obj.currentAmount;
      case 'targetAmount':
        return obj.targetAmount;
      case 'isIncome':
        return obj.isIncome;
      case 'type':
        return obj.type;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: ValueListenableBuilder<RealtimeFinanceSnapshot>(
          valueListenable: DuitKitaFinanceStore.financeNotifier,
          builder: (context, finance, _) {
            return ValueListenableBuilder<List<DuitKitaTransactionItem>>(
              valueListenable: DuitKitaFinanceStore.transactionsNotifier,
              builder: (context, storeTx, _) {
                return ValueListenableBuilder<List<TransactionItem>>(
                  valueListenable: TransactionData.transactionsNotifier,
                  builder: (context, legacyTx, _) {
                    return ValueListenableBuilder<List<DuitKitaBudgetCategory>>(
                      valueListenable: DuitKitaFinanceStore.budgetsNotifier,
                      builder: (context, budgets, _) {
                        return ValueListenableBuilder<List<SavingsTargetItem>>(
                          valueListenable: SavingsTargetData.targetsNotifier,
                          builder: (context, targets, _) {
                            double totalIncome = finance.income;
                            double totalExpense = finance.expense;

                            final Map<String, double> categoryTotals = {
                              for (final b in budgets) b.name: 0.0,
                            };

                            for (final b in budgets) {
                              categoryTotals[b.name] =
                                  (categoryTotals[b.name] ?? 0.0) + b.spent;
                            }

                            for (final tx in storeTx) {
                              if (tx.type == DuitKitaTransactionType.income) {
                                if (finance.income == 0) {
                                  totalIncome += tx.amount;
                                }
                              } else {
                                if (finance.expense == 0) {
                                  totalExpense += tx.amount;
                                }
                                final catKey = categoryTotals.keys.firstWhere(
                                  (k) =>
                                      k.toLowerCase() ==
                                      tx.category.toLowerCase(),
                                  orElse: () => tx.category,
                                );
                                if (budgets.every((b) => b.spent == 0)) {
                                  categoryTotals[catKey] =
                                      (categoryTotals[catKey] ?? 0.0) +
                                      tx.amount;
                                }
                              }
                            }

                            for (final tx in legacyTx) {
                              final amt = _readDoubleProp(tx, const [
                                'amount',
                                'nominal',
                              ]);
                              if (_readIsIncome(tx)) {
                                if (finance.income == 0 && storeTx.isEmpty) {
                                  totalIncome += amt;
                                }
                              } else {
                                if (finance.expense == 0 && storeTx.isEmpty) {
                                  totalExpense += amt;
                                }
                                final catName = _readStringProp(tx, const [
                                  'category',
                                  'categoryName',
                                  'title',
                                ], 'Kebutuhan Harian');
                                final matched = categoryTotals.keys.firstWhere(
                                  (k) =>
                                      k.toLowerCase() == catName.toLowerCase(),
                                  orElse: () => catName,
                                );
                                categoryTotals[matched] =
                                    (categoryTotals[matched] ?? 0.0) + amt;
                              }
                            }

                            final double savingsAllocated = targets
                                .fold<double>(
                                  0.0,
                                  (sum, t) =>
                                      sum +
                                      _readDoubleProp(t, const [
                                        'currentAmount',
                                        'amount',
                                      ]),
                                );
                            if (savingsAllocated > 0) {
                              categoryTotals['Target Tabungan'] =
                                  (categoryTotals['Target Tabungan'] ?? 0.0) +
                                  savingsAllocated;
                            }

                            final double periodMultiplier = _selectedMode == 2
                                ? 12.0
                                : _selectedMode == 1
                                ? 1.0
                                : 1.0;

                            final double displayIncome =
                                totalIncome * periodMultiplier;
                            final double displayExpense =
                                totalExpense * periodMultiplier;

                            const months = [
                              'Jan',
                              'Feb',
                              'Mar',
                              'Apr',
                              'Mei',
                              'Jun',
                            ];

                            final double activityRatio =
                                ((totalIncome + totalExpense) / 5000000)
                                    .clamp(0.0, 1.0)
                                    .toDouble();

                            final List<double> monthRatios = List.generate(
                              months.length,
                              (i) {
                                if (activityRatio == 0) {
                                  return 0.14;
                                }
                                final weight = [
                                  0.42,
                                  0.55,
                                  0.85,
                                  0.52,
                                  0.68,
                                  0.78,
                                ][i];
                                return (activityRatio * weight)
                                    .clamp(0.16, 1.0)
                                    .toDouble();
                              },
                            );

                            final sortedCategories = categoryTotals.entries
                                .toList();
                            if (_selectedMode == 1) {
                              sortedCategories.sort(
                                (a, b) => b.value.compareTo(a.value),
                              );
                            }

                            final double maxCatValue = sortedCategories
                                .fold<double>(
                                  0.0,
                                  (maxVal, e) =>
                                      e.value > maxVal ? e.value : maxVal,
                                );

                            return SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                18,
                                20,
                                28,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Laporan Keuangan',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 16),

                                  // Filter Bulanan / Kategori / Tahunan
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _ReportFilterChip(
                                          label: 'Bulanan',
                                          selected: _selectedMode == 0,
                                          onTap: () =>
                                              setState(() => _selectedMode = 0),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _ReportFilterChip(
                                          label: 'Kategori',
                                          selected: _selectedMode == 1,
                                          onTap: () =>
                                              setState(() => _selectedMode = 1),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _ReportFilterChip(
                                          label: 'Tahunan',
                                          selected: _selectedMode == 2,
                                          onTap: () =>
                                              setState(() => _selectedMode = 2),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 18),

                                  // Kartu Ringkasan Pemasukan & Pengeluaran
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(18),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: const Color(0xFFE2E8F0),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Ringkasan',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  Container(
                                                    width: 34,
                                                    height: 34,
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                        0xFFDCFCE7,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            10,
                                                          ),
                                                    ),
                                                    child: const Icon(
                                                      Icons
                                                          .arrow_downward_rounded,
                                                      color: Color(0xFF16A34A),
                                                      size: 18,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 10),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        const Text(
                                                          'Pemasukan',
                                                          style: TextStyle(
                                                            fontSize: 12,
                                                            color: Color(
                                                              0xFF64748B,
                                                            ),
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          height: 3,
                                                        ),
                                                        Text(
                                                          'Rp ${_formatCurrency(displayIncome)}',
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 15,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800,
                                                                color: Color(
                                                                  0xFF16A34A,
                                                                ),
                                                              ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  Container(
                                                    width: 34,
                                                    height: 34,
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                        0xFFFEE2E2,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            10,
                                                          ),
                                                    ),
                                                    child: const Icon(
                                                      Icons
                                                          .arrow_upward_rounded,
                                                      color: Color(0xFFEF4444),
                                                      size: 18,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 10),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        const Text(
                                                          'Pengeluaran',
                                                          style: TextStyle(
                                                            fontSize: 12,
                                                            color: Color(
                                                              0xFF64748B,
                                                            ),
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          height: 3,
                                                        ),
                                                        Text(
                                                          'Rp ${_formatCurrency(displayExpense)}',
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 15,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800,
                                                                color: Color(
                                                                  0xFFEF4444,
                                                                ),
                                                              ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 18),

                                  // Kartu Grafik Aktivitas Real-Time
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(18),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: const Color(0xFFE2E8F0),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Grafik Aktivitas',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                        const SizedBox(height: 22),
                                        SizedBox(
                                          height: 132,
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceAround,
                                            children: List.generate(
                                              months.length,
                                              (index) {
                                                final ratio =
                                                    monthRatios[index];
                                                final barColor =
                                                    index == months.length - 1
                                                    ? const Color(0xFF0F766E)
                                                    : const Color(0xFF34D399);
                                                return Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.end,
                                                  children: [
                                                    AnimatedContainer(
                                                      duration: const Duration(
                                                        milliseconds: 250,
                                                      ),
                                                      width: 18,
                                                      height: (92 * ratio)
                                                          .clamp(14, 92)
                                                          .toDouble(),
                                                      decoration: BoxDecoration(
                                                        color: barColor,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              8,
                                                            ),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 10),
                                                    Text(
                                                      months[index],
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        color: Color(
                                                          0xFF64748B,
                                                        ),
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              },
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 22),

                                  // Kategori Pengeluaran Real-Time
                                  const Text(
                                    'Kategori Pengeluaran',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  ...sortedCategories.map((entry) {
                                    final double val =
                                        entry.value * periodMultiplier;
                                    final double barRatio = maxCatValue > 0
                                        ? ((entry.value / maxCatValue)
                                              .clamp(0.0, 1.0)
                                              .toDouble())
                                        : 0.0;

                                    return Container(
                                      width: double.infinity,
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: const Color(0xFFE2E8F0),
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                entry.key,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFF0F172A),
                                                ),
                                              ),
                                              Text(
                                                'Rp ${_formatCurrency(val)}',
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w800,
                                                  color: Color(0xFF0F766E),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            child: LinearProgressIndicator(
                                              value: barRatio,
                                              minHeight: 7,
                                              backgroundColor: const Color(
                                                0xFFF1F5F9,
                                              ),
                                              valueColor:
                                                  const AlwaysStoppedAnimation<
                                                    Color
                                                  >(Color(0xFF10B981)),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _ReportFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ReportFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF0F766E) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? const Color(0xFF0F766E) : const Color(0xFFE2E8F0),
          ),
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
