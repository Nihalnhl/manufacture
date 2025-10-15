import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import '../bloc/mo_overview/mo_overview_bloc.dart';
import '../bloc/mo_overview/mo_overview_event.dart';
import '../bloc/mo_overview/mo_overview_state.dart';
import '../models/mo_work_order.dart';
import '../models/stock_move.dart';
import '../service/pdf_generator.dart';

class MOOverviewPage extends StatelessWidget {
  final List<dynamic> moItem;
  final List<StockMove> moveProducts;
  final List<MoWorkOrder> workOrders;

  const MOOverviewPage({
    super.key,
    required this.moItem,
    required this.moveProducts,
    required this.workOrders,
  });

  @override
  Widget build(BuildContext context) {
    print("qqqqqqqqq$moveProducts$workOrders");
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BlocProvider(
      create: (_) => MOOverviewBloc(
        isDark: isDark,
        moItem: moItem,
        moveProducts: moveProducts,
        workOrders: workOrders,
      )..add(LoadMOOverviewEvent()),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'MO Overview',
            style: GoogleFonts.inter(
              // letterSpacing: 0.5,
              color: isDark ? Colors.white : Colors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
          leading: IconButton(
            icon: Icon(
              HugeIcons.strokeRoundedArrowLeft01,
              color: isDark ? Colors.white : Colors.black,
              size: 28,
            ),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          automaticallyImplyLeading: false,
          // backgroundColor: Colors.white,
          actions: [
            TextButton.icon(
              onPressed: () async {
                final pdfGenerator = PdfGenerator(
                  moItem: moItem,
                  workOrders: workOrders,
                  moveProducts: moveProducts,
                  context: context,
                );
                await pdfGenerator.generateAndSavePdf();
              },
              icon: Icon(
                Icons.picture_as_pdf,
                color: isDark ? Colors.white : Color(0xFFC03355),
              ),
              label: Text(
                "Export PDF",
                style: GoogleFonts.inter(
                  color: isDark ? Colors.white : Color(0xFFC03355),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: BlocBuilder<MOOverviewBloc, MOOverviewState>(
            builder: (context, state) {
              if (state is MOOverviewLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is MOOverviewLoaded) {
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      state.headerCard,
                      const SizedBox(height: 24),
                      state.materialTable,
                    ],
                  ),
                );
              } else if (state is MOOverviewError) {
                return Center(
                  child: Text(
                    'Error: ${state.message}',
                    style: GoogleFonts.inter(color: Colors.red),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}
