import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:odoo_manufacturing_app/MO/pages/MoForm/bloc/product_move/product_move_event.dart';
import 'package:odoo_manufacturing_app/MO/pages/MoForm/bloc/product_move/product_move_state.dart';
import '../../models/stock_move.dart';
import '../../service/mo_form_service.dart';

class ProductMoveBloc extends Bloc<ProductMoveEvent, ProductMoveState> {
  final List<dynamic> moItem;
  final List<StockMove> moveProducts;

  ProductMoveBloc({required this.moItem, required this.moveProducts})
    : super(ProductMoveInitial()) {
    on<LoadProductMoveEvent>(_onLoadProductMoves);
  }

  Future<void> _onLoadProductMoves(
    LoadProductMoveEvent event,
    Emitter<ProductMoveState> emit,
  ) async {
    emit(ProductMoveLoading());

    try {
      final odooMoService = MoFormService();
      await odooMoService.initializeClient();

      final finishedMoveLineIds =
          moItem[0]['finished_move_line_ids'] as List<dynamic>;
      final finishedMoveLines = <dynamic>[];

      for (var lineId in finishedMoveLineIds) {
        final lines = await odooMoService.loadProductsMoveLine(lineId);
        finishedMoveLines.add(lines);
      }

      final moveLines = <dynamic>[];
      for (var move in moveProducts) {
        final lines = await odooMoService.loadProductsMoveLine(move.id);
        print("lines from moveProducts: $lines");
        moveLines.add(lines);
      }

      emit(ProductMoveLoaded(moveLines: finishedMoveLines + moveLines));
    } catch (e) {
      print("Error loading product moves: $e");
      emit(ProductMoveError(message: e.toString()));
    }
  }
}
