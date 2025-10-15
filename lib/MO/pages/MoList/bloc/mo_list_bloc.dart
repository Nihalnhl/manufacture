import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../services/manufacturing_order_service.dart';
import 'mo_list_event.dart';
import 'mo_list_state.dart';

class MOListBloc extends Bloc<MOListEvent, MOListState> {
  final ManufacturingOrderService _service;

  MOListBloc(this._service) : super(MOListInitial()) {
    on<FetchMOList>(_onFetchMOList);
  }

  Future<void> _onFetchMOList(
      FetchMOList event,
      Emitter<MOListState> emit,
      ) async {
    try {
      if (event.page == 0) emit(MOListLoading());

      String tz = event.userTz ??
          (await SharedPreferences.getInstance()).getString('userTimezone') ??
          'UTC';

      await _service.initializeClient();
      final results = await _service.fetchManufacturingOrders(
        event.page,
        event.itemsPerPage,
        searchTerm: event.searchTerm,
        scheduledDate: event.scheduledDate,
        endDate: event.endDate,
        status: event.status,
      );

      List<dynamic> allItems = results;

      if (state is MOListLoaded && event.page != 0) {
        allItems = List.from((state as MOListLoaded).moItems)..addAll(results);
      }
      final typedItems = allItems
          .where((e) => e is Map<String, dynamic>)
          .map((e) => e as Map<String, dynamic>)
          .toList();

      emit(MOListLoaded(typedItems, userTz: tz));

    } catch (e) {
      emit(MOListError(e.toString()));
    }
  }

}
