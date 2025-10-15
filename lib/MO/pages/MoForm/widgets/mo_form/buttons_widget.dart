import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../bloc/mo_form/mo_form_bloc.dart';
import '../../bloc/mo_form/mo_form_event.dart';
import '../../bloc/mo_form/mo_form_state.dart';
import 'dialogs/scrap_products_dialog.dart';

class ButtonsWidget extends StatelessWidget {
  const ButtonsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MoFormBloc, MoFormState>(
      builder: (context, state) {
        if (state.moItem.isEmpty) {
          return const SizedBox.shrink();
        }
        final isDark = Theme.of(context).brightness == Brightness.dark;

        final moItem = state.moItem;
        final isDraft = moItem.isNotEmpty && moItem[0]['state'] == 'draft';
        final isDone = moItem.isNotEmpty && moItem[0]['state'] == 'done';
        final isCancelled = moItem.isNotEmpty && moItem[0]['state'] == 'cancel';

        final moFormBloc = context.read<MoFormBloc>();

        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              if (isDraft) ...[
                ElevatedButton(
                  onPressed: () {
                    context.read<MoFormBloc>().add(ConfirmMo(moItem));
                  },
                  child: Text(
                    "Confirm",
                    style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                    foregroundColor: isDark ? Colors.white : const Color(0xFFC03355),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: isDark ? Colors.white : const Color(0xFFC03355),
                      ),
                    ),
                  ),


                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    context.read<MoFormBloc>().add(CancelMo(moItem));
                  },
                  child: Text(
                    "Cancel",
                    style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                    foregroundColor: isDark ? Colors.white : const Color(0xFFC03355),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: isDark ? Colors.white : const Color(0xFFC03355),
                      ),
                    ),
                  ),

                ),
              ],
              if (!isCancelled && !isDraft) ...[
                if (!isDone) ...[
                  ElevatedButton(
                    onPressed: () {
                      context.read<MoFormBloc>().add(ProduceAllMo(moItem));
                    },
                    child: Text(
                      "Produce All",
                      style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                      foregroundColor: isDark ? Colors.white : const Color(0xFFC03355),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(
                          color: isDark ? Colors.white : const Color(0xFFC03355),
                        ),
                      ),
                    ),

                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () {
                      context.read<MoFormBloc>().add(CancelMo(moItem));
                    },
                    child: Text(
                      "Cancel",
                      style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                      foregroundColor: isDark ? Colors.white : const Color(0xFFC03355),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(
                          color: isDark ? Colors.white : const Color(0xFFC03355),
                        ),
                      ),
                    ),

                  ),
                ],
                if (isDone) ...[
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () {
                      context.read<MoFormBloc>().add(UnbuildMo(moItem));
                    },
                    child: Text(
                      "Unbuild",
                      style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                      foregroundColor: isDark ? Colors.white : const Color(0xFFC03355),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(
                          color: isDark ? Colors.white : const Color(0xFFC03355),
                        ),
                      ),
                    ),

                  ),
                ],
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => ScrapProductsDialog(
                        productScrap: state.productScrap,
                        isDraft: isDraft,
                        onScrap: (productId, quantity, replenishQty) {
                          moFormBloc.add(
                            ScrapMo({
                              'product_id': productId,
                              'scrap_qty': quantity,
                              'should_replenish': replenishQty,
                              'production_id': moItem[0]['id'],
                            }),
                          );
                        },
                      ),
                    );
                  },
                  child: Text(
                    "Scrap",
                    style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                    foregroundColor: isDark ? Colors.white : const Color(0xFFC03355),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: isDark ? Colors.white : const Color(0xFFC03355),
                      ),
                    ),
                  ),

                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
