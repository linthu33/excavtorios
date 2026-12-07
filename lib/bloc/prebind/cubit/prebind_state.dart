part of 'prebind_cubit.dart';

@immutable
sealed class PrebindState {}

final class PrebindInitial extends PrebindState {}

final class PrebindLoading extends PrebindState {}

final class PrebindLoaded extends PrebindState {
  final PrebindData data;

  PrebindLoaded(this.data);
}

final class PrebindError extends PrebindState {
  final String message;

  PrebindError(this.message);
}
