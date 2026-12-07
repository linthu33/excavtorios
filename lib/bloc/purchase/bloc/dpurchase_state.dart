part of 'dpurchase_bloc.dart';

@immutable
sealed class DpurchaseState {}

final class DpurchaseInitial extends DpurchaseState {}

final class DpurchaseLoading extends DpurchaseState {}

final class DpurchaseLoaded extends DpurchaseState {
  final DieselPurchaseResponse response;

  DpurchaseLoaded(this.response);
}

final class DpurchaseActionSuccess extends DpurchaseState {
  final String message;

  DpurchaseActionSuccess(this.message);
}

final class DpurchaseFailure extends DpurchaseState {
  final String error;

  DpurchaseFailure(this.error);
}
