import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:odoo_manufacturing_app/Scrap/pages/scrap_detail_page.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:intl/intl.dart';
import '../../Dashboard/widgets/motion_provider.dart';
import '../bloc/scrap_bloc.dart';
import '../bloc/scrap_event.dart';
import '../bloc/scrap_state.dart';
import '../model/scrap.dart';

class ScrapListPage extends StatelessWidget {
  const ScrapListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BlocProvider(
      create: (_) => ScrapBloc()..add(LoadScrapItems()),
      child: BlocBuilder<ScrapBloc, ScrapState>(
        builder: (context, state) {
          Future<void> refreshScrap() async {
            print("sssssssssssssssssssssssseff");
            context.read<ScrapBloc>().add(LoadScrapItems());
          }

          if (state is ScrapLoading) {
            return ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: 5,
              itemBuilder: (context, index) => _buildShimmer(context),
            );
          } else if (state is ScrapError) {
            return Center(child: Text(state.message));
          } else if (state is ScrapLoaded) {
            final scrapItems = state.scrapItems;
            print("scrapItemsscrapItemsscrapItems$scrapItems");
            if (scrapItems.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.remove_moderator_outlined,
                      color: isDark ? Colors.white : Color(0xFFC03355),
                      size: 80,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'No scrap items found',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Color(0xFFC03355),
                      ),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<ScrapBloc>().add(LoadScrapItems());
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: scrapItems.length,
                itemBuilder: (context, index) =>
                    _buildScrapCard(context, scrapItems[index], refreshScrap),
              ),
            );
          }
          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildShimmer(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark?Color(0xFF2A2A2A):Colors.grey[300]!,
      highlightColor: Colors.grey.shade100,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 16, width: 150, color: Colors.white),
            const SizedBox(height: 10),
            Container(height: 14, width: double.infinity, color: Colors.white),
            const SizedBox(height: 10),
            Container(height: 14, width: 200, color: Colors.white),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(height: 36, width: 80, color: Colors.white),
                const SizedBox(width: 10),
                Container(height: 36, width: 80, color: Colors.white),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScrapCard(
    BuildContext context,
    ScrapItem scrap,
    Future<void> Function() refreshScrap,
  ) {
    print(scrap);
    String statusText;
    Color statusColor;

    switch (scrap.status.toLowerCase()) {
      case 'draft':
        statusText = 'Draft';
        statusColor = Colors.blue;
        break;
      case 'done':
        statusText = 'Done';
        statusColor = Colors.green;
        break;
      default:
        statusText = scrap.status.toUpperCase();
        statusColor = Colors.grey;
    }

    String formattedDate;
    if (scrap.date.isNotEmpty) {
      final rawDate = scrap.date;
      DateTime parsedDate = DateTime.parse("${rawDate}Z").toLocal();
      formattedDate = DateFormat('MM/dd/yyyy HH:mm:ss').format(parsedDate);
    } else {
      formattedDate = 'N/A';
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final motionProvider = Provider.of<MotionProvider>(context, listen: false);

    return GestureDetector(
      onTap: () {
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(
        //     builder: (context) =>
        //         ScrapDetailPage(scrap: scrap, refreshScrap: refreshScrap),
        //   ),
        // );
        Navigator.of(context).push(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                ScrapDetailPage(scrap: scrap, refreshScrap: refreshScrap),
            transitionDuration: motionProvider.reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 300),
            reverseTransitionDuration: motionProvider.reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 300),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              if (motionProvider.reduceMotion) return child;
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      },
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      scrap.name,
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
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
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.category, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    'Product: ${scrap.product}',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w400),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.date_range, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    'Date: ${formattedDate}',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w400),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.confirmation_num,
                    size: 16,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Quantity: ${scrap.quantity}',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w400),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
