import 'package:equatable/equatable.dart';

abstract class MoGraphEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadGraphData extends MoGraphEvent {
  final List<dynamic> moItems;
  final String filter;

  LoadGraphData({required this.moItems, this.filter = 'product_qty'});

  @override
  List<Object?> get props => [moItems, filter];
}

class ChangeChartType extends MoGraphEvent {
  final ChartType chartType;

  ChangeChartType(this.chartType);

  @override
  List<Object?> get props => [chartType];
}

enum ChartType { bar, pie, line }
