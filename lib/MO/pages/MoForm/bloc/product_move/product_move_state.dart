abstract class ProductMoveState {}

class ProductMoveInitial extends ProductMoveState {}

class ProductMoveLoading extends ProductMoveState {}

class ProductMoveLoaded extends ProductMoveState {
  final List<dynamic> moveLines;

  ProductMoveLoaded({required this.moveLines});
}

class ProductMoveError extends ProductMoveState {
  final String message;

  ProductMoveError({required this.message});
}
