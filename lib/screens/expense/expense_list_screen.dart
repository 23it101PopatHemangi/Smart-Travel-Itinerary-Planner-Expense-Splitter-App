import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../models/expense_model.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_constants.dart';
import '../../widgets/common/app_widgets.dart';
import '../../widgets/expense/expense_tile.dart';
import '../../services/expense_splitter_service.dart';
import 'expense_summary_screen.dart';

class ExpenseListScreen extends ConsumerStatefulWidget {
  final String tripId;
  final String currency;

  const ExpenseListScreen({
    super.key,
    required this.tripId,
    required this.currency,
  });

  @override
  ConsumerState<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends ConsumerState<ExpenseListScreen> {
  String? _filterCategory;
  String? _filterParticipantId;

  @override
  Widget build(BuildContext context) {
    final expenses = ref.watch(expensesProvider(widget.tripId));
    final participants = ref.watch(participantsProvider(widget.tripId));

    // Apply filters
    List<Expense> filteredExpenses = expenses;
    if (_filterCategory != null) {
      filteredExpenses =
          filteredExpenses.where((e) => e.category == _filterCategory).toList();
    }
    if (_filterParticipantId != null) {
      filteredExpenses = filteredExpenses
          .where((e) => e.paidByParticipantId == _filterParticipantId)
          .toList();
    }

    final particMap = {for (final p in participants) p.id: p};

    return Scaffold(
      body: Column(
        children: [
          // Summary header
          _buildSummaryHeader(expenses, participants.length),

          // Filter chips
          if (expenses.isNotEmpty) _buildFilterRow(participants),

          // Expense list
          Expanded(
            child: filteredExpenses.isEmpty
                ? EmptyStateWidget(
                    title: expenses.isEmpty
                        ? 'No Expenses Yet'
                        : 'No Expenses Match Filters',
                    subtitle: expenses.isEmpty
                        ? 'Add the first expense by tapping the + button'
                        : 'Try clearing the filters',
                    icon: Icons.receipt_long_rounded,
                    onAction: expenses.isEmpty
                        ? () => _showAddExpenseSheet(context)
                        : () => setState(() {
                              _filterCategory = null;
                              _filterParticipantId = null;
                            }),
                    actionLabel:
                        expenses.isEmpty ? 'Add Expense' : 'Clear Filters',
                  )
                : RefreshIndicator(
                    onRefresh: () async {
                      ref
                          .read(expensesProvider(widget.tripId).notifier)
                          .refresh();
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filteredExpenses.length,
                      itemBuilder: (context, index) {
                        final expense = filteredExpenses[index];
                        return ExpenseTile(
                          expense: expense,
                          paidBy: particMap[expense.paidByParticipantId],
                          currency: widget.currency,
                          animationIndex: index,
                          onTap: () =>
                              _showEditExpenseSheet(context, expense),
                          onDelete: () async {
                            await ref
                                .read(expensesProvider(widget.tripId)
                                    .notifier)
                                .deleteExpense(expense.id);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Expense deleted')),
                              );
                            }
                          },
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (expenses.isNotEmpty)
            FloatingActionButton.small(
              heroTag: 'settlement_fab',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ExpenseSummaryScreen(
                    tripId: widget.tripId,
                    currency: widget.currency,
                  ),
                ),
              ),
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              child: const Icon(Icons.balance_rounded),
            ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: 'add_expense_fab',
            onPressed: () => _showAddExpenseSheet(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Expense'),
            backgroundColor: AppColors.primaryStart,
            foregroundColor: Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryHeader(List<Expense> expenses, int participantCount) {
    final total = expenses.fold(0.0, (sum, e) => sum + e.amount);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: GradientCard(
              gradient: AppColors.primaryGradient,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Spent',
                      style: TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.currency}${total.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GradientCard(
              gradient: AppColors.purpleGradient,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Per Person',
                      style: TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.currency}${participantCount > 0 ? (total / participantCount).toStringAsFixed(0) : 0}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterRow(List participants) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          // Clear filter
          if (_filterCategory != null || _filterParticipantId != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: const Text('Clear'),
                selected: false,
                onSelected: (_) => setState(() {
                  _filterCategory = null;
                  _filterParticipantId = null;
                }),
                avatar: const Icon(Icons.clear_rounded, size: 14),
              ),
            ),

          // Category filters
          ...ExpenseCategory.values.map((cat) {
            final meta = AppConstants.expenseCategoryMeta[cat.name];
            final selected = _filterCategory == cat.name;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(meta?.label ?? cat.name),
                selected: selected,
                onSelected: (_) => setState(() =>
                    _filterCategory = selected ? null : cat.name),
                selectedColor: meta?.color.withValues(alpha: 0.2),
                checkmarkColor: meta?.color,
                labelStyle: TextStyle(
                  color: selected ? meta?.color : null,
                  fontSize: 12,
                ),
                avatar: Icon(meta?.icon, size: 14,
                    color: selected ? meta?.color : AppColors.lightSubtext),
              ),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _showAddExpenseSheet(BuildContext context,
      [Expense? existing]) async {
    final descController =
        TextEditingController(text: existing?.description ?? '');
    final amountController = TextEditingController(
        text: existing != null ? existing.amount.toStringAsFixed(0) : '');
    final notesController =
        TextEditingController(text: existing?.notes ?? '');

    final participants = ref.read(participantsProvider(widget.tripId));
    if (participants.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Add participants first before logging expenses!')),
      );
      return;
    }

    String selectedCategory =
        existing?.category ?? ExpenseCategory.food.name;
    String? paidById = existing?.paidByParticipantId ?? participants.first.id;
    Set<String> splitAmong = existing != null
        ? existing.splitAmongParticipantIds.toSet()
        : participants.map((p) => p.id).toSet();
    DateTime selectedDate = existing?.date ?? DateTime.now();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  existing != null ? 'Edit Expense' : 'Add Expense',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 20),

                // Description
                TextField(
                  controller: descController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Description *',
                    prefixIcon: Icon(Icons.receipt_rounded),
                  ),
                ),
                const SizedBox(height: 12),

                // Amount
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Amount *',
                    prefixIcon: const Icon(Icons.currency_rupee_rounded),
                    prefix: Text('${widget.currency} '),
                  ),
                ),
                const SizedBox(height: 12),

                // Date
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now()
                          .subtract(const Duration(days: 365)),
                      lastDate: DateTime.now()
                          .add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setModalState(() => selectedDate = picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                      color: Theme.of(context).inputDecorationTheme.fillColor,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded,
                            size: 18, color: AppColors.primaryStart),
                        const SizedBox(width: 12),
                        Text(DateFormat('MMMM d, yyyy')
                            .format(selectedDate)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Category
                Text('Category',
                    style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ExpenseCategory.values.map((cat) {
                      final meta =
                          AppConstants.expenseCategoryMeta[cat.name];
                      final selected = selectedCategory == cat.name;
                      return GestureDetector(
                        onTap: () => setModalState(
                            () => selectedCategory = cat.name),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: selected
                                ? meta?.color
                                : meta?.color.withValues(alpha: 0.1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(meta?.icon ?? Icons.circle,
                                  size: 14,
                                  color: selected
                                      ? Colors.white
                                      : meta?.color),
                              const SizedBox(width: 6),
                              Text(
                                meta?.label ?? cat.name,
                                style: TextStyle(
                                  color: selected
                                      ? Colors.white
                                      : meta?.color,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),

                // Paid by
                Text('Paid By',
                    style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: participants.map((p) {
                      final selected = paidById == p.id;
                      return GestureDetector(
                        onTap: () =>
                            setModalState(() => paidById = p.id),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: selected
                                ? AppColors.primaryStart
                                : AppColors.primaryStart
                                    .withValues(alpha: 0.1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ParticipantAvatar(
                                name: p.name,
                                avatarColor: p.avatarColor,
                                size: 20,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                p.name.split(' ').first,
                                style: TextStyle(
                                  color: selected
                                      ? Colors.white
                                      : AppColors.primaryStart,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),

                // Split among
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Split Among',
                        style: Theme.of(context).textTheme.labelLarge),
                    TextButton(
                      onPressed: () => setModalState(() {
                        if (splitAmong.length == participants.length) {
                          splitAmong.clear();
                        } else {
                          splitAmong =
                              participants.map((p) => p.id).toSet();
                        }
                      }),
                      child: Text(
                        splitAmong.length == participants.length
                            ? 'Deselect All'
                            : 'Select All',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: participants.map((p) {
                    final selected = splitAmong.contains(p.id);
                    final amount = splitAmong.isNotEmpty
                        ? (double.tryParse(amountController.text) ?? 0) /
                            splitAmong.length
                        : 0.0;

                    return GestureDetector(
                      onTap: () => setModalState(() {
                        if (selected) {
                          splitAmong.remove(p.id);
                        } else {
                          splitAmong.add(p.id);
                        }
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: selected
                              ? AppColors.success.withValues(alpha: 0.15)
                              : Colors.grey.withValues(alpha: 0.1),
                          border: Border.all(
                            color: selected
                                ? AppColors.success
                                : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (selected)
                              const Icon(Icons.check_circle_rounded,
                                  size: 14, color: AppColors.success)
                            else
                              const Icon(Icons.radio_button_unchecked_rounded,
                                  size: 14,
                                  color: AppColors.lightSubtext),
                            const SizedBox(width: 5),
                            Text(
                              p.name.split(' ').first,
                              style: TextStyle(
                                color: selected
                                    ? AppColors.success
                                    : AppColors.lightSubtext,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (selected &&
                                double.tryParse(amountController.text) !=
                                    null) ...[
                              const SizedBox(width: 4),
                              Text(
                                '₹${amount.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  color: AppColors.success,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final desc = descController.text.trim();
                      final amtStr = amountController.text.trim();
                      final amount = double.tryParse(amtStr);

                      if (desc.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Please enter a description')),
                        );
                        return;
                      }
                      if (amount == null || amount <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Please enter a valid amount')),
                        );
                        return;
                      }
                      if (paidById == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Please select who paid')),
                        );
                        return;
                      }
                      if (splitAmong.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  'Please select at least one person to split with')),
                        );
                        return;
                      }

                      final expense = Expense(
                        id: existing?.id ?? const Uuid().v4(),
                        tripId: widget.tripId,
                        description: desc,
                        amount: amount,
                        paidByParticipantId: paidById!,
                        splitAmongParticipantIds: splitAmong.toList(),
                        category: selectedCategory,
                        date: selectedDate,
                        createdAt: existing?.createdAt ?? DateTime.now(),
                        notes: notesController.text.trim().isEmpty
                            ? null
                            : notesController.text.trim(),
                      );

                      if (existing != null) {
                        await ref
                            .read(expensesProvider(widget.tripId).notifier)
                            .updateExpense(expense);
                      } else {
                        await ref
                            .read(expensesProvider(widget.tripId).notifier)
                            .addExpense(expense);
                      }

                      if (context.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(existing != null
                                ? '✅ Expense updated!'
                                : '✅ Expense added!'),
                          ),
                        );
                      }
                    },
                    child: Text(
                        existing != null ? 'Update Expense' : 'Add Expense'),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditExpenseSheet(BuildContext context, Expense expense) {
    _showAddExpenseSheet(context, expense);
  }
}
