import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:odoo_manufacturing_app/MO/pages/MoForm/pages/mo_overview_page.dart';
import 'package:odoo_manufacturing_app/MO/pages/MoForm/pages/product_move_page.dart';
import 'package:odoo_manufacturing_app/MO/pages/MoForm/pages/scraps_page.dart';
import 'package:odoo_manufacturing_app/MO/pages/MoForm/pages/traceability_page.dart';
import 'package:odoo_manufacturing_app/MO/pages/MoForm/pages/unbuild_page.dart';
import 'package:provider/provider.dart';

import '../../../../../Dashboard/widgets/motion_provider.dart';
import '../../bloc/mo_form/mo_form_bloc.dart';

class SmartTabsWidget extends StatelessWidget {
  final List<dynamic> moItem;
  final List<dynamic> unbuildOrders;
  final List<dynamic> scrapProduct;

  const SmartTabsWidget({
    super.key,
    required this.moItem,
    required this.unbuildOrders,
    required this.scrapProduct,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<MoFormBloc>().state;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final motionProvider = Provider.of<MotionProvider>(context, listen: false);

    final Color buttonColor = isDark ? Colors.white : const Color(0xFFC03355);
    final Color textColor = isDark ? Colors.black : Colors.white;

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        if (moItem.isNotEmpty && moItem[0]['unbuild_count'] > 0)
          _buildSmartButton(
            context,
            icon: Icons.refresh,
            label: "Unbuilds (${moItem[0]['unbuild_count']})",
            onPressed: () {
              Navigator.of(context).push(
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) => UnbuildPage(
                    unbuildOrders: unbuildOrders,
                  ),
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
              // Navigator.push(
              //   context,
              //   MaterialPageRoute(
              //     builder: (_) => UnbuildPage(unbuildOrders: unbuildOrders),
              //   ),
              // );
            },
            buttonColor: buttonColor,
            textColor: textColor,
          ),
        if (moItem.isNotEmpty && moItem[0]['scrap_count'] > 0)
          _buildSmartButton(
            context,
            icon: Icons.compare_arrows,
            label: "Scraps (${moItem[0]['scrap_count']})",
            onPressed: () {
              // Navigator.push(
              //   context,
              //   MaterialPageRoute(
              //     builder: (_) => ScrapPage(scrapProduct: scrapProduct),
              //   ),
              // );
              Navigator.of(context).push(
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) => ScrapPage(
                    scrapProduct: scrapProduct,
                  ),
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
            buttonColor: buttonColor,
            textColor: textColor,
          ),
        if (state.showOverviewSmartTab)
          _buildSmartButton(
            context,
            icon: Icons.dashboard,
            label: "Overview",
            onPressed: () {
              // Navigator.push(
              //   context,
              //   MaterialPageRoute(
              //     builder: (_) => MOOverviewPage(
              //       moItem: moItem,
              //       moveProducts: state.moveProducts,
              //       workOrders: state.workOrders,
              //     ),
              //   ),
              // );
              Navigator.of(context).push(
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) => MOOverviewPage(
                    moItem: moItem,
                    moveProducts: state.moveProducts,
                    workOrders: state.workOrders,
                  ),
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
            buttonColor: buttonColor,
            textColor: textColor,
          ),
        if (moItem.isNotEmpty && moItem[0]['state'] == 'done') ...[
          if (state.showProductMoveSmartTab)
            _buildSmartButton(
              context,
              icon: Icons.move_to_inbox,
              label: "Product Move",
              onPressed: () {
                // Navigator.push(
                //   context,
                //   MaterialPageRoute(
                //     builder: (_) => ProductMovePage(
                //       moItem: moItem,
                //       moveProducts: state.moveProducts,
                //     ),
                //   ),
                // );

                Navigator.of(context).push(
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) => ProductMovePage(
                      moItem: moItem,
                      moveProducts: state.moveProducts,
                    ),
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
              buttonColor: buttonColor,
              textColor: textColor,
            ),
          if (state.showTraceabilitySmartTab)
            _buildSmartButton(
              context,
              icon: Icons.track_changes,
              label: "Traceability",
              onPressed: () {
                Navigator.of(context).push(
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) => TraceabilityPage(
                      moItem: moItem,
                      moveProducts: state.moveProducts,
                    ),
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
                // Navigator.push(
                //   context,
                //   MaterialPageRoute(
                //     builder: (_) => TraceabilityPage(
                //       moItem: moItem,
                //       moveProducts: state.moveProducts,
                //     ),
                //   ),
                // );
              },
              buttonColor: buttonColor,
              textColor: textColor,
            ),
        ],
      ],
    );
  }

  /// Helper Widget for consistent smart buttons
  Widget _buildSmartButton(
      BuildContext context, {
        required IconData icon,
        required String label,
        required VoidCallback onPressed,
        required Color buttonColor,
        required Color textColor,
      }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, color: textColor),
      label: Text(
        label,
        style: GoogleFonts.inter(
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: buttonColor,
        foregroundColor: textColor,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        elevation: 2,
      ),
    );
  }
}
