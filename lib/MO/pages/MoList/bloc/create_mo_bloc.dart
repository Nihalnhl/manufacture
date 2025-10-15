import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:odoo_manufacturing_app/MO/pages/MoList/service/mo_list_service.dart';

import '../../MoForm/service/mo_form_service.dart';
import 'create_mo_event.dart';
import 'create_mo_state.dart';

class CreateMOBloC extends Bloc<CreateMOEvent, CreateMOState> {
  final MoListService _moListService;

  CreateMOBloC(this._moListService) : super(CreateMOState.initial()) {
    on<LoadCreateMOData>(_onLoadCreateMOData);
    on<CreateManufacturingOrder>(_onCreateManufacturingOrder);
  }

  Future<void> _onLoadCreateMOData(
      LoadCreateMOData event,
      Emitter<CreateMOState> emit,
      ) async {
    emit(state.copyWith(isLoading: true, errorMessage: ''));

    try {
      // Load all required data for creation
      final products = await _moListService.loadProducts();
      final boms = await _moListService.loadBom();
      final users = await _moListService.loadUsers();

      emit(state.copyWith(
        isLoading: false,
        products: products,
        billOfMaterial: boms,
        users: users,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load data: ${e.toString()}',
      ));
    }
  }

  Future<void> _onCreateManufacturingOrder(
      CreateManufacturingOrder event,
      Emitter<CreateMOState> emit,
      ) async {
    emit(state.copyWith(isLoading: true, errorMessage: ''));

    try {
      print("event.moDataevent.moDatadfghjk${event.moData}");
      // Validate required fields
      if (event.moData['moCreate']['product_id'] == null) {
        emit(state.copyWith(
          isLoading: false,
          errorMessage: 'Product is required',
        ));
        return;
      }

      // Create the manufacturing order
      final success = await _moListService.createNewManufacturingOrder(event.moData);

      if (success) {
        emit(state.copyWith(
          isLoading: false,
          isSuccess: true,
        ));
      } else {
        emit(state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to create Manufacturing Order',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Error creating Manufacturing Order: ${e.toString()}',
      ));
    }
  }
}