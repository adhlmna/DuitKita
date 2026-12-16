import 'package:flutter/material.dart';

class SavingsTargetItem {
  final String title;
  final double currentAmount;
  final double targetAmount;
  final IconData icon;

  SavingsTargetItem({
    required this.title,
    required this.currentAmount,
    required this.targetAmount,
    required this.icon,
  });

  double get progress {
    if (targetAmount <= 0) return 0.0;
    return (currentAmount / targetAmount).clamp(0.0, 1.0);
  }

  double get percentage {
    if (targetAmount <= 0) return 0.0;
    return ((currentAmount / targetAmount) * 100).clamp(0.0, 100.0);
  }

  SavingsTargetItem copyWith({
    String? title,
    double? currentAmount,
    double? targetAmount,
    IconData? icon,
  }) {
    return SavingsTargetItem(
      title: title ?? this.title,
      currentAmount: currentAmount ?? this.currentAmount,
      targetAmount: targetAmount ?? this.targetAmount,
      icon: icon ?? this.icon,
    );
  }
}

class SavingsTargetData {
  // Global Notifier agar data tersimpan dan tersinkronisasi secara realtime
  static final ValueNotifier<List<SavingsTargetItem>> targetsNotifier =
      ValueNotifier<List<SavingsTargetItem>>([]);

  // Fungsi untuk menambah target tabungan baru
  static void addTarget(SavingsTargetItem newItem) {
    targetsNotifier.value = [newItem, ...targetsNotifier.value];
  }

  // Fungsi untuk mengedit / memperbarui target tabungan berdasarkan index
  static void updateTarget(int index, SavingsTargetItem updatedItem) {
    final currentList = targetsNotifier.value;
    if (index < 0 || index >= currentList.length) return;

    final newList = List<SavingsTargetItem>.from(currentList);
    newList[index] = updatedItem;
    targetsNotifier.value = newList;
  }

  // Fungsi opsional untuk menyetor / menambah nominal ke tabungan yang sudah ada
  static void depositToTarget(int index, double depositAmount) {
    final currentList = targetsNotifier.value;
    if (index < 0 || index >= currentList.length || depositAmount <= 0) return;

    final item = currentList[index];
    final newList = List<SavingsTargetItem>.from(currentList);
    newList[index] = item.copyWith(
      currentAmount: item.currentAmount + depositAmount,
    );
    targetsNotifier.value = newList;
  }

  // Fungsi untuk menghapus target tabungan berdasarkan index
  static void removeTarget(int index) {
    final currentList = targetsNotifier.value;
    if (index < 0 || index >= currentList.length) return;

    final newList = List<SavingsTargetItem>.from(currentList);
    newList.removeAt(index);
    targetsNotifier.value = newList;
  }
}
