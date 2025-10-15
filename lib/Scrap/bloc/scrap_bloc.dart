import 'package:flutter_bloc/flutter_bloc.dart';
import '../service/scrap_service.dart';
import '../model/scrap.dart';
import 'scrap_event.dart';
import 'scrap_state.dart';

class ScrapBloc extends Bloc<ScrapEvent, ScrapState> {
  ScrapBloc() : super(ScrapInitial()) {
    on<LoadScrapItems>(_onLoadScrapItems);
  }

  Future<void> _onLoadScrapItems(
      LoadScrapItems event, Emitter<ScrapState> emit) async {
    emit(ScrapLoading());
    try {
      final scrapService = ScrapService();
      await scrapService.initializeClient();
      print("11111111111111111111111");
      final items = await scrapService.loadScrap();
      print("itemsitemsitemss$items");
      emit(ScrapLoaded(items));
    } catch (e) {
      print("cggggggggggggggggg$e");
      emit(ScrapError('Failed to load scrap items'));
    }
  }
}
