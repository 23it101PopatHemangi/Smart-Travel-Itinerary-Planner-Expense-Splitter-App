import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_constants.dart';
import '../../widgets/common/app_widgets.dart';

class ParticipantScreen extends ConsumerStatefulWidget {
  final String tripId;

  const ParticipantScreen({super.key, required this.tripId});

  @override
  ConsumerState<ParticipantScreen> createState() => _ParticipantScreenState();
}

class _ParticipantScreenState extends ConsumerState<ParticipantScreen> {
  @override
  Widget build(BuildContext context) {
    final participants = ref.watch(participantsProvider(widget.tripId));

    return Scaffold(
      body: participants.isEmpty
          ? EmptyStateWidget(
              title: 'No Participants Yet',
              subtitle: 'Add people to split expenses with',
              icon: Icons.people_outline_rounded,
              onAction: () => _showAddParticipantDialog(),
              actionLabel: 'Add Person',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: participants.length,
              itemBuilder: (context, index) {
                final p = participants[index];
                final balances = ref.watch(
                    participantBalancesProvider(widget.tripId));
                final balance = balances[p.id];
                final netBalance = balance?.netBalance ?? 0;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Theme.of(context).cardTheme.color,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      ParticipantAvatar(
                        name: p.name,
                        avatarColor: p.avatarColor,
                        size: 48,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name,
                                style: Theme.of(context).textTheme.titleMedium),
                            if (p.email != null && p.email!.isNotEmpty)
                              Text(p.email!,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(fontSize: 12)),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  balance != null
                                      ? 'Paid: ₹${balance.totalPaid.toStringAsFixed(0)}'
                                      : 'No expenses',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Net balance indicator
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: netBalance >= 0
                              ? AppColors.success.withValues(alpha: 0.12)
                              : AppColors.error.withValues(alpha: 0.12),
                        ),
                        child: Text(
                          netBalance >= 0
                              ? '+₹${netBalance.abs().toStringAsFixed(0)}'
                              : '-₹${netBalance.abs().toStringAsFixed(0)}',
                          style: TextStyle(
                            color: netBalance >= 0
                                ? AppColors.success
                                : AppColors.error,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () => _confirmDelete(p.id, p.name),
                        icon: const Icon(Icons.person_remove_rounded,
                            size: 20, color: AppColors.error),
                      ),
                    ],
                  ),
                )
                    .animate(delay: Duration(milliseconds: index * 60))
                    .fadeIn()
                    .slideX(begin: 0.1, end: 0);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddParticipantDialog,
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('Add Person'),
        backgroundColor: AppColors.primaryStart,
        foregroundColor: Colors.white,
      ),
    );
  }

  Future<void> _showAddParticipantDialog() async {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    String selectedColor = AppConstants.avatarColors[0];

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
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
                Text('Add Participant',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 20),

                TextField(
                  controller: nameController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Name *',
                    prefixIcon: Icon(Icons.person_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email (optional)',
                    prefixIcon: Icon(Icons.email_rounded),
                  ),
                ),
                const SizedBox(height: 16),

                // Color picker
                Text('Avatar Color',
                    style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 8),
                SizedBox(
                  height: 44,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: AppConstants.avatarColors.length,
                    itemBuilder: (ctx, i) {
                      final colorStr = AppConstants.avatarColors[i];
                      final color = Color(int.parse(colorStr));
                      final selected = selectedColor == colorStr;
                      return GestureDetector(
                        onTap: () =>
                            setModalState(() => selectedColor = colorStr),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: color,
                            border: Border.all(
                              color: selected ? Colors.white : Colors.transparent,
                              width: 2,
                            ),
                            boxShadow: selected
                                ? [BoxShadow(
                                    color: color.withValues(alpha: 0.5),
                                    blurRadius: 8)]
                                : null,
                          ),
                          child: selected
                              ? const Icon(Icons.check_rounded,
                                  color: Colors.white, size: 18)
                              : null,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final name = nameController.text.trim();
                      if (name.isEmpty) return;

                      // Check duplicates
                      final existing =
                          ref.read(participantsProvider(widget.tripId));
                      if (existing.any(
                          (p) => p.name.toLowerCase() == name.toLowerCase())) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Participant already exists!')),
                        );
                        return;
                      }

                      await ref
                          .read(participantsProvider(widget.tripId).notifier)
                          .addParticipant(
                            name: name,
                            email: emailController.text.trim(),
                            avatarColor: selectedColor,
                          );
                      if (context.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Add Participant'),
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

  Future<void> _confirmDelete(String id, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Remove Participant'),
        content: Text('Remove "$name" from this trip?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(participantsProvider(widget.tripId).notifier)
          .deleteParticipant(id);
    }
  }
}
