import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/mo_work_order.dart';
import '../../models/stock_move.dart';
import '../../widgets/mo_overview_widgets.dart';
import 'mo_overview_event.dart';
import 'mo_overview_state.dart';

class MOOverviewBloc extends Bloc<MOOverviewEvent, MOOverviewState> {
  final bool isDark;
  final List<dynamic> moItem;
  final List<StockMove> moveProducts;
  final List<MoWorkOrder> workOrders;

  MOOverviewBloc({
    required this.isDark,
    required this.moItem,
    required this.moveProducts,
    required this.workOrders,
  }) : super(MOOverviewLoading()) {
    on<LoadMOOverviewEvent>(_onLoadMOOverview);
  }

  Future<void> _onLoadMOOverview(
    LoadMOOverviewEvent event,
    Emitter<MOOverviewState> emit,
  ) async {
    try {
      emit(MOOverviewLoading());

      final headerCard = await buildHeaderCard(
        isDark,
        moItem,
        moveProducts,
        workOrders,
      );

      print("movxxxxxxxeProducts$moveProducts");
      final materialTable = await buildMaterialTable(isDark,moveProducts, workOrders);

      emit(
        MOOverviewLoaded(headerCard: headerCard, materialTable: materialTable),
      );
    } catch (e) {
      emit(MOOverviewError(message: e.toString()));
    }
  }
}
