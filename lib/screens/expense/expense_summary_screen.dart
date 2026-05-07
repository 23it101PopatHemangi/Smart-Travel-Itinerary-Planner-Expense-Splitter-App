import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math' as math;
import '../../providers/app_providers.dart';
import '../../models/settlement_model.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_constants.dart';
import '../../widgets/common/app_widgets.dart';
import '../../services/expense_splitter_service.dart';

class ExpenseSummaryScreen extends ConsumerWidget {
  final String tripId;
  final String currency;

  const ExpenseSummaryScreen({
    super.key,
    required this.tripId,
    required this.currency,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settlements = ref.watch(settlementsProvider(tripId));
    final balances = ref.watch(participantBalancesProvider(tripId));
    final expenses = ref.watch(expensesProvider(tripId));
    final participants = ref.watch(participantsProvider(tripId));

    final byCategory = ExpenseSplitterService.getExpensesByCategory(expenses);
    final total = ExpenseSplitterService.getTotalExpenses(expenses);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Expense Summary'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () => _shareReport(context, settlements, balances, total),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Total amount card
            _buildTotalCard(context, total, expenses.length, participants.length),
            const SizedBox(height: 20),

            // Pie Chart
            if (byCategory.isNotEmpty) ...[
              _buildSectionTitle(context, '📊 Spending by Category'),
              const SizedBox(height: 12),
              _buildPieChart(context, byCategory, total),
              const SizedBox(height: 20),
            ],

            // Balances
            if (balances.isNotEmpty) ...[
              _buildSectionTitle(context, '⚖️ Participant Balances'),
              const SizedBox(height: 12),
              ...balances.values.toList().asMap().entries.map((entry) =>
                  _buildBalanceCard(context, entry.value, entry.key)),
              const SizedBox(height: 20),
            ],

            // Settlements
            _buildSectionTitle(context, '💸 Who Pays Whom'),
            const SizedBox(height: 12),
            if (settlements.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: AppColors.success.withValues(alpha: 0.1),
                  border: Border.all(
                      color: AppColors.success.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: AppColors.success),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'All settled up! 🎉 No pending payments.',
                        style: TextStyle(
                          color: AppColors.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...settlements.asMap().entries.map((entry) =>
                  _buildSettlementCard(context, entry.value, ref, entry.key)),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalCard(
      BuildContext context, double total, int expenseCount, int participantCount) {
    return GradientCard(
      gradient: AppColors.primaryGradient,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Trip Expenses',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            '$currency${total.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildMiniStat('$expenseCount', 'Expenses'),
              Container(
                  height: 20,
                  width: 1,
                  color: Colors.white30,
                  margin: const EdgeInsets.symmetric(horizontal: 16)),
              _buildMiniStat('$participantCount', 'People'),
              Container(
                  height: 20,
                  width: 1,
                  color: Colors.white30,
                  margin: const EdgeInsets.symmetric(horizontal: 16)),
              _buildMiniStat(
                '$currency${participantCount > 0 ? (total / participantCount).toStringAsFixed(0) : 0}',
                'Per Person',
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1);
  }

  Widget _buildMiniStat(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(title,
        style: Theme.of(context)
            .textTheme
            .titleLarge
            ?.copyWith(fontWeight: FontWeight.w700));
  }

  Widget _buildPieChart(
      BuildContext context, Map<String, double> byCategory, double total) {
    final colors = [
      AppColors.food,
      AppColors.transport,
      AppColors.accommodation,
      AppColors.activity,
      AppColors.shopping,
      AppColors.other,
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Theme.of(context).cardTheme.color,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: CustomPaint(
              painter: _PieChartPainter(byCategory: byCategory, total: total),
              child: const SizedBox(width: 200, height: 200),
            ),
          ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.8, 0.8)),
          const SizedBox(height: 16),
          // Legend
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: byCategory.entries.map((entry) {
              final meta = AppConstants.expenseCategoryMeta[entry.key];
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12, height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: meta?.color,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${meta?.label ?? entry.key}: $currency${entry.value.toStringAsFixed(0)}',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontSize: 12),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard(
      BuildContext context, ParticipantBalance balance, int index) {
    final isPositive = balance.netBalance >= 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Theme.of(context).cardTheme.color,
        border: Border.all(
          color: isPositive
              ? AppColors.success.withValues(alpha: 0.2)
              : AppColors.error.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ParticipantAvatar(name: balance.participantName, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(balance.participantName,
                    style: Theme.of(context).textTheme.titleMedium),
                Text(
                  'Paid: $currency${balance.totalPaid.toStringAsFixed(0)} · Owes: $currency${balance.totalOwed.toStringAsFixed(0)}',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: isPositive
                      ? AppColors.success.withValues(alpha: 0.12)
                      : AppColors.error.withValues(alpha: 0.12),
                ),
                child: Text(
                  '${isPositive ? '+' : ''}$currency${balance.netBalance.toStringAsFixed(0)}',
                  style: TextStyle(
                    color: isPositive ? AppColors.success : AppColors.error,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                isPositive ? 'Gets back' : 'Owes',
                style: TextStyle(
                  fontSize: 10,
                  color: isPositive ? AppColors.success : AppColors.error,
                ),
              ),
            ],
          ),
        ],
      ),
    )
        .animate(delay: Duration(milliseconds: index * 80))
        .fadeIn()
        .slideX(begin: 0.1);
  }

  Widget _buildSettlementCard(
      BuildContext context, Settlement s, WidgetRef ref, int index) {
    final participants = ref.read(participantsProvider(tripId));
    final fromParticipant =
        participants.firstWhere((p) => p.id == s.fromParticipantId,
            orElse: () => participants.first);
    final toParticipant =
        participants.firstWhere((p) => p.id == s.toParticipantId,
            orElse: () => participants.first);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          colors: [
            AppColors.primaryStart.withValues(alpha: 0.05),
            AppColors.primaryEnd.withValues(alpha: 0.05),
          ],
        ),
        border: Border.all(
            color: AppColors.primaryStart.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8, offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ParticipantAvatar(name: fromParticipant.name, size: 40),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              children: [
                Text(
                  fromParticipant.name.split(' ').first,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'pays $currency${s.amount.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_rounded,
                          color: Colors.white, size: 12),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ParticipantAvatar(name: toParticipant.name, size: 40),
          const SizedBox(width: 4),
          Text(
            toParticipant.name.split(' ').first,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontSize: 12),
          ),
        ],
      ),
    )
        .animate(delay: Duration(milliseconds: index * 80))
        .fadeIn()
        .slideY(begin: 0.1);
  }

  void _shareReport(BuildContext context, List<Settlement> settlements,
      Map<String, ParticipantBalance> balances, double total) {
    final sb = StringBuffer();
    sb.writeln('📊 Trip Expense Summary');
    sb.writeln('Total: $currency${total.toStringAsFixed(2)}\n');
    sb.writeln('Settlements:');
    for (final s in settlements) {
      final fromName = balances.values
          .firstWhere((b) => b.participantId == s.fromParticipantId,
              orElse: () => balances.values.first)
          .participantName;
      final toName = balances.values
          .firstWhere((b) => b.participantId == s.toParticipantId,
              orElse: () => balances.values.first)
          .participantName;
      sb.writeln('$fromName → $toName: $currency${s.amount.toStringAsFixed(2)}');
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Trip Report'),
        content: Text(sb.toString()),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close')),
        ],
      ),
    );
  }
}

/// Custom pie chart painter - no external dependency needed
class _PieChartPainter extends CustomPainter {
  final Map<String, double> byCategory;
  final double total;

  _PieChartPainter({required this.byCategory, required this.total});

  static const _colors = [
    AppColors.food, AppColors.transport, AppColors.accommodation,
    AppColors.activity, AppColors.shopping, AppColors.other,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width < size.height ? size.width : size.height) / 2 - 10;
    final innerRadius = radius * 0.5;

    double startAngle = -3.14159 / 2;
    int colorIdx = 0;

    for (final entry in byCategory.entries) {
      if (total <= 0) break;
      final sweep = (entry.value / total) * 2 * 3.14159;
      final paint = Paint()
        ..style = PaintingStyle.fill
        ..color = _colors[colorIdx % _colors.length];

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle, sweep, true, paint,
      );
      startAngle += sweep;
      colorIdx++;
    }

    // White donut hole
    canvas.drawCircle(center, innerRadius,
        Paint()..color = Colors.white..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(_PieChartPainter old) =>
      old.byCategory != byCategory || old.total != total;
}
