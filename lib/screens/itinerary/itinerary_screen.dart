import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../models/itinerary_item_model.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_constants.dart';
import '../../widgets/common/app_widgets.dart';

class ItineraryScreen extends ConsumerStatefulWidget {
  final String tripId;

  const ItineraryScreen({super.key, required this.tripId});

  @override
  ConsumerState<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends ConsumerState<ItineraryScreen> {
  final Set<int> _expandedDays = {1};

  @override
  Widget build(BuildContext context) {
    final notifier = ref.watch(itineraryProvider(widget.tripId).notifier);
    final grouped = notifier.groupedByDay;
    final trip = ref.watch(selectedTripProvider);

    if (grouped.isEmpty) {
      return EmptyStateWidget(
        title: 'No Itinerary Yet',
        subtitle: 'Start planning your activities day by day!',
        icon: Icons.map_outlined,
        onAction: () => _showAddItemSheet(context, trip?.startDate),
        actionLabel: 'Add Activity',
      );
    }

    final days = grouped.keys.toList()..sort();

    return Scaffold(
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: days.length,
        itemBuilder: (context, i) {
          final day = days[i];
          final items = grouped[day]!;
          final isExpanded = _expandedDays.contains(day);
          final dayDate = trip?.startDate.add(Duration(days: day - 1));

          return _buildDaySection(day, dayDate, items, isExpanded);
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddItemSheet(context, trip?.startDate),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Activity'),
        backgroundColor: AppColors.primaryStart,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildDaySection(
    int day,
    DateTime? date,
    List<ItineraryItem> items,
    bool isExpanded,
  ) {
    final completedCount = items.where((i) => i.isCompleted).length;
    final dateStr = date != null
        ? DateFormat('EEEE, MMM d').format(date)
        : 'Day $day';

    return Column(
      children: [
        // Day header
        GestureDetector(
          onTap: () => setState(() {
            if (isExpanded) {
              _expandedDays.remove(day);
            } else {
              _expandedDays.add(day);
            }
          }),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: isExpanded
                  ? AppColors.primaryGradient
                  : null,
              color: isExpanded
                  ? null
                  : Theme.of(context).cardTheme.color,
              boxShadow: isExpanded
                  ? [BoxShadow(
                      color: AppColors.primaryStart.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )]
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isExpanded
                        ? Colors.white.withValues(alpha: 0.2)
                        : AppColors.primaryStart.withValues(alpha: 0.1),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$day',
                    style: TextStyle(
                      color: isExpanded ? Colors.white : AppColors.primaryStart,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Day $day',
                        style: TextStyle(
                          color: isExpanded ? Colors.white : null,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        dateStr,
                        style: TextStyle(
                          color: isExpanded
                              ? Colors.white70
                              : AppColors.lightSubtext,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                // Progress badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isExpanded
                        ? Colors.white.withValues(alpha: 0.2)
                        : AppColors.primaryStart.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$completedCount/${items.length}',
                    style: TextStyle(
                      color: isExpanded ? Colors.white : AppColors.primaryStart,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: isExpanded ? Colors.white : AppColors.lightSubtext,
                ),
              ],
            ),
          ),
        ),

        // Timeline items (expanded)
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: isExpanded
              ? Padding(
                  padding: const EdgeInsets.only(left: 20, bottom: 8),
                  child: Column(
                    children: List.generate(items.length, (idx) {
                      return _buildTimelineItem(items[idx], idx, items.length);
                    }),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    ).animate(delay: Duration(milliseconds: day * 50)).fadeIn().slideY(begin: 0.1);
  }

  Widget _buildTimelineItem(ItineraryItem item, int index, int total) {
    final meta = AppConstants.itineraryCategoryMeta[item.category];
    final isLast = index == total - 1;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline line
          Column(
            children: [
              Container(
                width: 20, height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: item.isCompleted
                      ? const LinearGradient(
                          colors: [AppColors.success, Color(0xFF06B6D4)])
                      : meta?.gradient ?? AppColors.primaryGradient,
                ),
                child: Icon(
                  item.isCompleted
                      ? Icons.check_rounded
                      : meta?.icon ?? Icons.circle,
                  color: Colors.white,
                  size: 11,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: AppColors.primaryStart.withValues(alpha: 0.2),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),

          // Item card
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: Theme.of(context).cardTheme.color,
                border: item.isCompleted
                    ? Border.all(
                        color: AppColors.success.withValues(alpha: 0.3))
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8, offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                decoration: item.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: item.isCompleted
                                    ? AppColors.lightSubtext
                                    : null,
                              ),
                        ),
                      ),
                      // Check button
                      GestureDetector(
                        onTap: () => ref
                            .read(itineraryProvider(widget.tripId).notifier)
                            .toggleComplete(item.id),
                        child: Container(
                          width: 28, height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: item.isCompleted
                                ? AppColors.success.withValues(alpha: 0.15)
                                : Colors.grey.withValues(alpha: 0.1),
                            border: Border.all(
                              color: item.isCompleted
                                  ? AppColors.success
                                  : Colors.grey.shade400,
                              width: 1.5,
                            ),
                          ),
                          child: item.isCompleted
                              ? const Icon(Icons.check_rounded,
                                  color: AppColors.success, size: 16)
                              : null,
                        ),
                      ),
                      const SizedBox(width: 4),
                      // Delete
                      GestureDetector(
                        onTap: () => ref
                            .read(itineraryProvider(widget.tripId).notifier)
                            .deleteItem(item.id),
                        child: const Icon(Icons.close_rounded,
                            size: 18, color: AppColors.lightSubtext),
                      ),
                    ],
                  ),
                  if (item.description != null &&
                      item.description!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.description!,
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (item.time != null) ...[
                        const Icon(Icons.access_time_rounded,
                            size: 12, color: AppColors.lightSubtext),
                        const SizedBox(width: 3),
                        Text(item.time!,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontSize: 11)),
                        const SizedBox(width: 10),
                      ],
                      if (item.location != null &&
                          item.location!.isNotEmpty) ...[
                        const Icon(Icons.location_on_outlined,
                            size: 12, color: AppColors.lightSubtext),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            item.location!,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontSize: 11),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: meta?.color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          meta?.label ?? 'Other',
                          style: TextStyle(
                            color: meta?.color,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddItemSheet(BuildContext context, DateTime? tripStart) async {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final locationController = TextEditingController();
    String selectedCategory = ItineraryCategory.sightseeing.name;
    int selectedDay = 1;
    String? selectedTime;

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
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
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
                Text('Add Activity',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 20),

                TextField(
                  controller: titleController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Activity Title *',
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                    prefixIcon: Icon(Icons.description_rounded),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: locationController,
                  decoration: const InputDecoration(
                    labelText: 'Location (optional)',
                    prefixIcon: Icon(Icons.location_on_rounded),
                  ),
                ),
                const SizedBox(height: 16),

                // Day & Time row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Day', style: Theme.of(context).textTheme.labelLarge),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<int>(
                                value: selectedDay,
                                isExpanded: true,
                                items: List.generate(10, (i) => i + 1)
                                    .map((d) => DropdownMenuItem(
                                        value: d, child: Text('Day $d')))
                                    .toList(),
                                onChanged: (v) =>
                                    setModalState(() => selectedDay = v!),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Time', style: Theme.of(context).textTheme.labelLarge),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () async {
                              final time = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay.now(),
                              );
                              if (time != null) {
                                setModalState(() => selectedTime =
                                    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}');
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.access_time_rounded, size: 18),
                                  const SizedBox(width: 8),
                                  Text(selectedTime ?? 'Pick time'),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Category
                Text('Category', style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: ItineraryCategory.values.map((cat) {
                    final meta = AppConstants.itineraryCategoryMeta[cat.name];
                    final selected = selectedCategory == cat.name;
                    return GestureDetector(
                      onTap: () =>
                          setModalState(() => selectedCategory = cat.name),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: selected
                              ? meta?.color
                              : meta?.color.withValues(alpha: 0.1),
                          border: Border.all(
                            color: selected
                                ? meta?.color ?? Colors.grey
                                : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(meta?.icon ?? Icons.circle,
                                size: 14,
                                color: selected ? Colors.white : meta?.color),
                            const SizedBox(width: 6),
                            Text(
                              meta?.label ?? cat.name,
                              style: TextStyle(
                                color: selected ? Colors.white : meta?.color,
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
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final title = titleController.text.trim();
                      if (title.isEmpty) return;

                      final itemDate = tripStart != null
                          ? tripStart.add(Duration(days: selectedDay - 1))
                          : DateTime.now();

                      final item = ItineraryItem(
                        id: const Uuid().v4(),
                        tripId: widget.tripId,
                        title: title,
                        description: descController.text.trim().isEmpty
                            ? null
                            : descController.text.trim(),
                        date: itemDate,
                        time: selectedTime,
                        location: locationController.text.trim().isEmpty
                            ? null
                            : locationController.text.trim(),
                        category: selectedCategory,
                        createdAt: DateTime.now(),
                        dayNumber: selectedDay,
                      );

                      await ref
                          .read(itineraryProvider(widget.tripId).notifier)
                          .addItem(item);

                      // Auto-expand the day we just added to
                      setState(() => _expandedDays.add(selectedDay));
                      if (context.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Add to Itinerary'),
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
}
