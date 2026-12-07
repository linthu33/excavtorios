part of 'dpurchase_bloc.dart';

@immutable
sealed class DpurchaseEvent {}

final class FetchPurchasesEvent extends DpurchaseEvent {
  final int page;
  final int limit;

  FetchPurchasesEvent({this.page = 1, this.limit = 10});
}

final class CreatePurchaseEvent extends DpurchaseEvent {
  final DieselPurchase purchase;

  CreatePurchaseEvent(this.purchase);
}

final class UpdatePurchaseEvent extends DpurchaseEvent {
  final String id;
  final DieselPurchase purchase;

  UpdatePurchaseEvent({required this.id, required this.purchase});
}

final class DeletePurchaseEvent extends DpurchaseEvent {
  final String id;

  DeletePurchaseEvent(this.id);
}
