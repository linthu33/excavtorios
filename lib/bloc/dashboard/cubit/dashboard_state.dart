part of 'dashboard_cubit.dart';

sealed class DashboardState {}

final class DashboardInitial extends DashboardState {}

final class DashboardLoading extends DashboardState {}

final class DashboardLoaded extends DashboardState {
  final DashboardResponse data;
  DashboardLoaded(this.data);
}

final class DashboardError extends DashboardState {
  final String message;
  DashboardError(this.message);
}
