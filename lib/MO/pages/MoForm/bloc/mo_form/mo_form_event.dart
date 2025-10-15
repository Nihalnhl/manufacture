import 'package:equatable/equatable.dart';

abstract class MoFormEvent extends Equatable {
  const MoFormEvent();

  @override
  List<Object?> get props => [];
}

class LoadMoFormData extends MoFormEvent {
  final int moId;

  const LoadMoFormData(this.moId);

  @override
  List<Object?> get props => [moId];
}

class TickWorkOrder extends MoFormEvent {}

class UpdateManufacturingDetails extends MoFormEvent {
  final Map<String, dynamic> updatedDetails;
  final int moId;

  const UpdateManufacturingDetails(this.updatedDetails, this.moId);

  @override
  List<Object?> get props => [updatedDetails, moId];
}

class StartWorkOrder extends MoFormEvent {
  final int moId;
  final int workOrderId;

  const StartWorkOrder(this.moId, this.workOrderId);

  @override
  List<Object?> get props => [moId, workOrderId];
}

class PauseWorkOrder extends MoFormEvent {
  final int moId;
  final int workOrderId;

  const PauseWorkOrder(this.moId, this.workOrderId);

  @override
  List<Object?> get props => [moId, workOrderId];
}

class StopWorkOrder extends MoFormEvent {
  final int moId;
  final int workOrderId;

  const StopWorkOrder(this.moId, this.workOrderId);

  @override
  List<Object?> get props => [moId, workOrderId];
}

class BlockWorkOrder extends MoFormEvent {
  final int moId;
  final int workOrderId;
  final int? workCenterId;
  final int? reasonId;
  final String? description;

  const BlockWorkOrder({
    required this.moId,
    required this.workOrderId,
    this.workCenterId,
    this.reasonId,
    this.description,
  });

  @override
  List<Object?> get props => [
    moId,
    workOrderId,
    workCenterId,
    reasonId,
    description,
  ];
}

class UnblockWorkOrder extends MoFormEvent {
  final int moId;
  final int workOrderId;
  final int? workCenterId;

  const UnblockWorkOrder(this.moId, this.workOrderId, this.workCenterId);

  @override
  List<Object?> get props => [moId, workOrderId, workCenterId];
}

class ScrapMo extends MoFormEvent {
  final Map<String, dynamic> scrapDetails;

  const ScrapMo(this.scrapDetails);

  @override
  List<Object?> get props => [scrapDetails];
}

class ProduceAllMo extends MoFormEvent {
  final List<dynamic> moItem;

  const ProduceAllMo(this.moItem);

  @override
  List<Object?> get props => [moItem];
}

class UnbuildMo extends MoFormEvent {
  final List<dynamic> moItem;

  const UnbuildMo(this.moItem);

  @override
  List<Object?> get props => [moItem];
}

class CancelMo extends MoFormEvent {
  final List<dynamic> moItem;

  const CancelMo(this.moItem);

  @override
  List<Object?> get props => [moItem];
}

class ConfirmMo extends MoFormEvent {
  final List<dynamic> moItem;

  const ConfirmMo(this.moItem);

  @override
  List<Object?> get props => [moItem];
}

class UpdateProductMove extends MoFormEvent {
  final int productMoveId;
  final int productId;
  final String productName;
  final double quantity;
  final double toConsume;

  const UpdateProductMove({
    required this.productMoveId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.toConsume,
  });

  @override
  List<Object?> get props => [
    productMoveId,
    productId,
    productName,
    quantity,
    toConsume,
  ];
}

class AddProductToLine extends MoFormEvent {
  final int moId;
  final int productId;
  final String productName;
  final double toConsume;
  final double quantity;
  final int moProductId;

  const AddProductToLine({
    required this.moId,
    required this.productId,
    required this.productName,
    required this.toConsume,
    required this.quantity,
    required this.moProductId,
  });

  @override
  List<Object?> get props => [
    moId,
    productId,
    productName,
    toConsume,
    quantity,
    moProductId,
  ];
}

class DeleteProductMove extends MoFormEvent {
  final int productMoveId;

  const DeleteProductMove(this.productMoveId);

  @override
  List<Object?> get props => [productMoveId];
}

class UpdateConsume extends MoFormEvent {
  final int productMoveId;
  final bool picked;

  const UpdateConsume(this.productMoveId, this.picked);

  @override
  List<Object?> get props => [productMoveId, picked];
}

class UpdateEditingField extends MoFormEvent {
  final String? field;

  const UpdateEditingField(this.field);

  @override
  List<Object?> get props => [field];
}
