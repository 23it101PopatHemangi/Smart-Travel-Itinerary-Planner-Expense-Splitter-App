import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../models/trip_model.dart';
import '../../theme/app_theme.dart';
import '../common/app_widgets.dart';

/// Premium trip card with hero animation support
class TripCard extends StatelessWidget {
  final Trip trip;
  final double totalExpenses;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final int animationIndex;

  const TripCard({
    super.key,
    required this.trip,
    required this.totalExpenses,
    required this.onTap,
    this.onDelete,
    this.animationIndex = 0,
  });

  LinearGradient get _cardGradient {
    final gradients = [
      AppColors.primaryGradient,
      AppColors.purpleGradient,
      AppColors.blueGradient,
      AppColors.sunsetGradient,
    ];
    return gradients[trip.destination.hashCode.abs() % gradients.length];
  }

  Color get _statusColor {
    if (trip.isOngoing) return AppColors.success;
    if (trip.isUpcoming) return AppColors.info;
    return AppColors.darkSubtext;
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM d');
    final currencyFormat = NumberFormat.compact();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: _cardGradient.colors.first.withValues(alpha: 0.3),
              blurRadius: 20,
              spreadRadius: 0,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // Gradient background
              Container(
                height: 200,
                decoration: BoxDecoration(gradient: _cardGradient),
              ),

              // Pattern overlay
              Positioned.fill(
                child: CustomPaint(painter: _PatternPainter()),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Status badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6, height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _statusColor,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                trip.status,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (onDelete != null)
                          GestureDetector(
                            onTap: onDelete,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.white, size: 16,
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Trip name
                    Text(
                      trip.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 4),

                    // Destination
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded,
                            color: Colors.white70, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          trip.destination,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Stats row
                    Row(
                      children: [
                        _StatPill(
                          icon: Icons.calendar_today_rounded,
                          text:
                              '${dateFormat.format(trip.startDate)} – ${dateFormat.format(trip.endDate)}',
                        ),
                        const SizedBox(width: 8),
                        _StatPill(
                          icon: Icons.people_rounded,
                          text: '${trip.participantIds.length} people',
                        ),
                        const SizedBox(width: 8),
                        _StatPill(
                          icon: Icons.account_balance_wallet_rounded,
                          text:
                              '${trip.currency}${currencyFormat.format(totalExpenses)}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: animationIndex * 80))
        .fadeIn(duration: 500.ms)
        .slideX(begin: -0.1, end: 0, duration: 500.ms, curve: Curves.easeOut);
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String text;

  const _StatPill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 12),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter for card background pattern
class _PatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.fill;

    // Draw circles for decorative pattern
    canvas.drawCircle(
      Offset(size.width + 40, -40), 120, paint);
    canvas.drawCircle(
      Offset(size.width - 20, size.height + 20), 80, paint);
    canvas.drawCircle(
      Offset(-30, size.height - 10), 60, paint);
  }

  @override
  bool shouldRepaint(_PatternPainter oldDelegate) => false;
}
