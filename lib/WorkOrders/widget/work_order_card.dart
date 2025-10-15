import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../model/work_order.dart';

class WorkOrderCard extends StatelessWidget {
  final WorkOrder workOrder;
  final bool isBlocked;
  final bool isStarted;
  final Duration realDuration;
  final Function()? onStart;
  final Function()? onPause;
  final Function()? onDone;
  final Function()? onBlock;
  final Function()? onUnblock;

  const WorkOrderCard({
    super.key,
    required this.workOrder,
    required this.isBlocked,
    required this.realDuration,
    this.isStarted = false,
    this.onStart,
    this.onPause,
    this.onDone,
    this.onBlock,
    this.onUnblock,
  });

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    } else if (minutes > 0) {
      return '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    } else {
      return '00:${seconds.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    String statusText;

    switch (workOrder.status.toLowerCase()) {
      case 'pending':
        statusText = 'Waiting for another WO';
        statusColor = Colors.teal;
        break;
      case 'waiting':
        statusText = 'Waiting for Components';
        statusColor = Colors.amber;
        break;
      case 'ready':
        statusText = 'Ready';
        statusColor = Colors.blue;
        break;
      case 'progress':
        statusText = 'In Progress';
        statusColor = Colors.orange;
        break;
      case 'done':
        statusText = 'Finished';
        statusColor = Colors.green;
        break;
      case 'cancel':
        statusText = 'Cancelled';
        statusColor = Colors.redAccent;
        break;
      default:
        statusText = workOrder.status.toUpperCase();
        statusColor = Colors.grey;
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    "Operation: ${workOrder.operation}",
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isDark ? Colors.white : Color(0xFFC03355),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    statusText,
                    style: GoogleFonts.inter(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Work Center: ${workOrder.workCenter}',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Product: ${workOrder.product}',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Quantity: ${workOrder.quantity}',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Expected Duration: ${workOrder.formattedExpectedDuration}',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Real Duration: ${_formatDuration(realDuration)}',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (workOrder.status.toLowerCase() != 'done') ...[
                  if (!isStarted) ...[
                    ElevatedButton(
                      onPressed: onStart,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark? Colors.white: Color(0xFFC03355),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),

                      child: Text(
                        'Start',
                        style: GoogleFonts.inter(
                          color: isDark? Colors.black: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ] else ...[
                    ElevatedButton(
                      onPressed: onPause,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        side: BorderSide(
                          color: isDark? Colors.white: Color(0xFFC03355),
                          width: 2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Pause',
                        style: GoogleFonts.inter(
                          color: isDark? Colors.white: Color(0xFFC03355),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: onDone,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark? Colors.white: Color(0xFFC03355),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'Done',
                        style: GoogleFonts.inter(
                          color: isDark? Colors.black: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
