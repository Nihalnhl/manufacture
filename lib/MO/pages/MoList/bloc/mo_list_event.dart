import 'package:equatable/equatable.dart';

abstract class MOListEvent extends Equatable {
  const MOListEvent();

  @override
  List<Object?> get props => [];
}

class FetchMOList extends MOListEvent {
  final int page;
  final int itemsPerPage;
  final String searchTerm;
  final DateTime? scheduledDate;
  final DateTime? endDate;
  final String? status;
  final String? userTz;
  final String selectedView;

  const FetchMOList({
    this.page = 0,
    this.itemsPerPage = 10,
    this.searchTerm = '',
    this.scheduledDate,
    this.endDate,
    this.status,
    this.userTz,
    this.selectedView = "list",
  });

  @override
  List<Object?> get props => [
    page,
    itemsPerPage,
    searchTerm,
    status,
    scheduledDate,
    endDate,
    userTz,
  ];
}
