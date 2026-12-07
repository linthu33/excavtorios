part of 'excavator_bloc.dart';

@immutable
sealed class ExcavatorState {}

final class ExcavatorInitial extends ExcavatorState {}

final class ExcavatorLoading extends ExcavatorState {}

final class ExcavatorLoaded extends ExcavatorState {
  final ExcavatorResModel response;
  ExcavatorLoaded({required this.response});
}

// Create, Update, Delete အောင်မြင်သွားသောအခါ ပြမည့် State
final class ExcavatorActionSuccess extends ExcavatorState {
  final String message;
  ExcavatorActionSuccess({required this.message});
}

final class ExcavatorError extends ExcavatorState {
  final String message;
  ExcavatorError({required this.message});
}
