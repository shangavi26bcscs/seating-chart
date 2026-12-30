import 'package:material_ui/material_ui.dart';

import '../models/seat.dart';
import '../theme/app_theme.dart';

/// Displays an individual seat card inside the classroom seating grid.
class SeatTile extends StatelessWidget {
  const SeatTile({
    super.key,
    required this.seat,
    required this.isSelected,
    required this.selectionMode,
    required this.onTap,
    this.onLongPress,
  });

  final Seat seat;
  final bool isSelected;
  final bool selectionMode;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final occupied = seat.isOccupied;

    final Color bgColor;
    final Color borderColor;
    final double borderWidth;

    if (isSelected) {
      bgColor = AppTheme.selectedBg;
      borderColor = AppTheme.selectedAccent;
      borderWidth = 2.2;
    } else if (occupied) {
      bgColor = AppTheme.occupiedBg;
      borderColor = AppTheme.occupiedBorder;
      borderWidth = 1.6;
    } else {
      bgColor = AppTheme.emptyBg;
      borderColor = AppTheme.emptyBorder;
      borderWidth = 1.2;
    }

    return Semantics(
      button: true,
      label: occupied
          ? 'Seat ${seat.seatNumber}, ${seat.studentName}'
          : 'Seat ${seat.seatNumber}, empty',
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: 108,
            height: 90,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor, width: borderWidth),
              boxShadow: occupied && !isSelected
                  ? const [
                      BoxShadow(
                        color: Color(0x140F766E),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.selectedAccent
                            : (occupied
                                ? AppTheme.secondary
                                : const Color(0xFFE2E8F0)),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${seat.seatNumber}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: (isSelected || occupied)
                              ? Colors.white
                              : AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (selectionMode)
                      Icon(
                        isSelected
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 16,
                        color: isSelected
                            ? AppTheme.selectedAccent
                            : AppTheme.textMuted,
                      )
                    else
                      Text(
                        seat.gridCode,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: occupied
                              ? AppTheme.secondary
                              : AppTheme.textMuted,
                        ),
                      ),
                  ],
                ),
                const Spacer(),
                if (occupied) ...[
                  Row(
                    children: [
                      const Icon(
                        Icons.person_rounded,
                        size: 14,
                        color: AppTheme.secondary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          seat.studentName!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.occupiedText,
                            height: 1.15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.add_rounded,
                          size: 18,
                          color: AppTheme.textMuted,
                        ),
                        Text(
                          'Empty',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
