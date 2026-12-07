part of 'dbalance_bloc.dart';

@immutable
sealed class DbalanceEvent {}

final class FetchBalancesEvent extends DbalanceEvent {
  final int page;
  final int limit;

  FetchBalancesEvent({this.page = 1, this.limit = 10});
}

final class CreateBalanceEvent extends DbalanceEvent {
  final DieselBalance balance;

  CreateBalanceEvent(this.balance);
}

final class UpdateBalanceEvent extends DbalanceEvent {
  final String id;
  final DieselBalance balance;

  UpdateBalanceEvent({required this.id, required this.balance});
}

final class DeleteBalanceEvent extends DbalanceEvent {
  final String id;

  DeleteBalanceEvent(this.id);
}
