import 'package:flutter/material.dart';
import 'dashboard_screen.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  double _parseNominal(String rawText) {
    final digitsOnly = rawText.replaceAll(RegExp(r'[^0-9]'), '');
    return double.tryParse(digitsOnly) ?? 0;
  }

  void _openAddModal({required bool isIncome}) {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    String selectedTag = isIncome ? 'Gaji' : 'Makan';

    final tags = isIncome
        ? const ['Gaji', 'Freelance', 'Bonus', 'Penjualan']
        : const ['Makan', 'Bensin', 'Tagihan', 'Belanja'];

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
                    isIncome ? 'Catat Pemasukan' : 'Catat Pengeluaran',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Otomatis memperbarui saldo, ringkasan, dan daftar transaksi.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: tags.map((tag) {
                      final active = selectedTag == tag;
                      return ChoiceChip(
                        label: Text(tag),
                        selected: active,
                        selectedColor: isIncome
                            ? const Color(0xFFDCFCE7)
                            : const Color(0xFFFEE2E2),
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: active
                              ? (isIncome
                                    ? const Color(0xFF15803D)
                                    : const Color(0xFFDC2626))
                              : const Color(0xFF475569),
                        ),
                        onSelected: (_) {
                          setModalState(() {
                            selectedTag = tag;
                            if (noteController.text.trim().isEmpty) {
                              noteController.text = tag;
                            }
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
                      labelText: 'Catatan',
                      hintText: isIncome
                          ? 'Contoh: Gaji bulanan / Proyek'
                          : 'Contoh: Makan siang / Bensin Vario',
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

                        final note = noteController.text.trim().isEmpty
                            ? selectedTag
                            : noteController.text.trim();

                        if (isIncome) {
                          DuitKitaFinanceStore.addIncome(nominal, note: note);
                        } else {
                          DuitKitaFinanceStore.addExpense(nominal, note: note);
                        }

                        Navigator.pop(sheetContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isIncome
                                  ? 'Pemasukan Rp ${DuitKitaFinanceStore.formatCurrency(nominal)} tersimpan'
                                  : 'Pengeluaran Rp ${DuitKitaFinanceStore.formatCurrency(nominal)} tersimpan',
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: DuitKitaTransactionTabContent(
        onAddIncome: () => _openAddModal(isIncome: true),
        onAddExpense: () => _openAddModal(isIncome: false),
      ),
    );
  }
}
