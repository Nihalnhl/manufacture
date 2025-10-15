import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

Widget buildMoveStatus(String? status) {
  String statusText = '';
  Color statusColor = Colors.grey;

  switch ((status ?? '').toLowerCase()) {
    case 'draft':
      statusText = 'New';
      statusColor = Colors.teal;
      break;
    case 'waiting':
      statusText = 'Waiting Another Move';
      statusColor = Colors.amber;
      break;
    case 'confirmed':
      statusText = 'Waiting Availability';
      statusColor = Colors.blue;
      break;
    case 'partially_available':
      statusText = 'Partially Available';
      statusColor = Colors.orange;
      break;
    case 'done':
      statusText = 'Done';
      statusColor = Colors.green;
      break;
    case 'assigned':
      statusText = 'Available';
      statusColor = Colors.blue;
      break;
    case 'cancel':
      statusText = 'Cancelled';
      statusColor = Colors.redAccent;
      break;
    default:
      statusText = (status ?? 'UNKNOWN').toUpperCase();
      statusColor = Colors.grey;
  }

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: statusColor,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      statusText,
      style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold),
    ),
  );
}
