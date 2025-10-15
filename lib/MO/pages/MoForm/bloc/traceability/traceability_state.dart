abstract class TraceabilityState {}

class TraceabilityInitial extends TraceabilityState {}

class TraceabilityLoading extends TraceabilityState {}

class TraceabilityLoaded extends TraceabilityState {
  final List<dynamic> productDetails;
  final List<dynamic> moveLines;

  TraceabilityLoaded({required this.productDetails, required this.moveLines});
}

class TraceabilityError extends TraceabilityState {
  final String message;

  TraceabilityError({required this.message});
}
