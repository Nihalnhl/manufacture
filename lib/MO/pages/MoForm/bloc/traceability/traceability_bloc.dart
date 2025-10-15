import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/stock_move.dart';
import '../../service/mo_form_service.dart';
import 'traceability_event.dart';
import 'traceability_state.dart';

class TraceabilityBloc extends Bloc<TraceabilityEvent, TraceabilityState> {
  final List<dynamic> moItem;
  final List<StockMove> moveProducts;

  TraceabilityBloc({required this.moItem, required this.moveProducts})
    : super(TraceabilityInitial()) {
    on<LoadTraceabilityEvent>(_onLoadTraceability);
  }

  Future<void> _onLoadTraceability(
    LoadTraceabilityEvent event,
    Emitter<TraceabilityState> emit,
  ) async {
    emit(TraceabilityLoading());

    try {
      final odooMoService = MoFormService();
      await odooMoService.initializeClient();

      final productDetails = await odooMoService.loadProductDetails(
        moItem[0]['product_id'][0],
      );

      final moveLines = <dynamic>[];
      for (var move in moveProducts) {
        final lines = await odooMoService.loadProductsMoveLine(move.id);
        moveLines.add(lines);
      }

      emit(
        TraceabilityLoaded(
          productDetails: productDetails,
          moveLines: moveLines,
        ),
      );
    } catch (e) {
      emit(TraceabilityError(message: e.toString()));
    }
  }
}
