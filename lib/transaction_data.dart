import 'package:flutter/material.dart';

class TransactionItem {
  final String title;
  final String category;
  final String date;
  final double amount;
  final bool isIncome;
  final IconData icon;

  TransactionItem({
    required this.title,
    required this.category,
    required this.date,
    required this.amount,
    required this.isIncome,
    required this.icon,
  });
}

class TransactionData {
  // List awal dikosongkan agar user dapat mengisi data transaksi secara manual & realtime
  static final ValueNotifier<List<TransactionItem>> transactionsNotifier =
      ValueNotifier<List<TransactionItem>>([]);

  // Total Pemasukan Realtime
  static double get totalIncome {
    double total = 0;
    for (var tx in transactionsNotifier.value) {
      if (tx.isIncome) {
        total += tx.amount;
      }
    }
    return total;
  }

  // Total Pengeluaran Realtime
  static double get totalExpense {
    double total = 0;
    for (var tx in transactionsNotifier.value) {
      if (!tx.isIncome) {
        total += tx.amount;
      }
    }
    return total;
  }

  // Saldo Utama (Pemasukan - Pengeluaran)
  static double get totalBalance => totalIncome - totalExpense;

  // Fungsi untuk memasukkan transaksi baru secara realtime
  static void addTransaction(TransactionItem newItem) {
    transactionsNotifier.value = [newItem, ...transactionsNotifier.value];
  }
}
