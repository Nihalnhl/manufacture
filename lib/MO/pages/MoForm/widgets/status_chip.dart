import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

Widget buildStatusChip(String? status) {
  String statusText = '';
  Color statusColor = Colors.grey;

  switch ((status ?? '').toLowerCase()) {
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

Widget buildStatusMrp(String? status) {
  String statusText = '';
  Color statusColor = Colors.grey;

  switch ((status ?? '').toLowerCase()) {
    case 'draft':
      statusText = 'Draft';
      statusColor = Colors.blue;
      break;
    case 'confirmed':
      statusText = 'Confirmed';
      statusColor = Colors.teal;
      break;
    case 'progress':
      statusText = 'In Progress';
      statusColor = Colors.orange;
      break;
    case 'to_close':
      statusText = 'To Close';
      statusColor = Colors.green;
      break;
    case 'done':
      statusText = 'Done';
      statusColor = Colors.green[900]!;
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
