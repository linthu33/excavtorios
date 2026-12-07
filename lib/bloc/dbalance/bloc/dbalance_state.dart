part of 'dbalance_bloc.dart';

@immutable
sealed class DbalanceState {}

final class DbalanceInitial extends DbalanceState {}

final class DbalanceLoading extends DbalanceState {}

final class DbalanceLoaded extends DbalanceState {
  final DieselBalanceResponse response;

  DbalanceLoaded(this.response);
}

final class DbalanceActionSuccess extends DbalanceState {
  final String message;

  DbalanceActionSuccess(this.message);
}

final class DbalanceFailure extends DbalanceState {
  final String error;

  DbalanceFailure(this.error);
}
