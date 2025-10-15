import 'package:flutter/material.dart';

abstract class MOOverviewState {}

class MOOverviewLoading extends MOOverviewState {}

class MOOverviewLoaded extends MOOverviewState {
  final Widget headerCard;
  final Widget materialTable;

  MOOverviewLoaded({required this.headerCard, required this.materialTable});
}

class MOOverviewError extends MOOverviewState {
  final String message;

  MOOverviewError({required this.message});
}
