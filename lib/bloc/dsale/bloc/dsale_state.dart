part of 'dsale_bloc.dart';

@immutable
sealed class DsaleState {}

final class DsaleInitial extends DsaleState {}

final class DsaleLoading extends DsaleState {}

// Get Sales Success
final class DsaleLoaded extends DsaleState {
  final DieselSaleResponse response;

  DsaleLoaded(this.response);
}

// Action Success State (Create / Update / Delete ပြုလုပ်ပြီးပါက ပြသရန်)
final class DsaleActionSuccess extends DsaleState {
  final String message;

  DsaleActionSuccess(this.message);
}

// Error State
final class DsaleFailure extends DsaleState {
  final String error;

  DsaleFailure(this.error);
}
