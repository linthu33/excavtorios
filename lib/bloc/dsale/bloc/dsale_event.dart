part of 'dsale_bloc.dart';

@immutable
sealed class DsaleEvent {}

// Fetch Sales (Read with Pagination)
final class FetchSalesEvent extends DsaleEvent {
  final int page;
  final int limit;

  FetchSalesEvent({this.page = 1, this.limit = 10});
}

// Create Sale
final class CreateSaleEvent extends DsaleEvent {
  final DieselSale sale;

  CreateSaleEvent(this.sale);
}

// Update Sale
final class UpdateSaleEvent extends DsaleEvent {
  final String id;
  final DieselSale sale;

  UpdateSaleEvent({required this.id, required this.sale});
}

// Delete Sale
final class DeleteSaleEvent extends DsaleEvent {
  final String id;

  DeleteSaleEvent(this.id);
}
