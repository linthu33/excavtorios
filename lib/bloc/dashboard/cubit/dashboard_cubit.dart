import 'package:excaui/models/dashboard_model.dart';
import 'package:excaui/repo/dashboard_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final DashboardRepository repository;

  DashboardCubit({required this.repository}) : super(DashboardInitial());

  Future<void> fetchDashboard() async {
    emit(DashboardLoading());
    try {
      final response = await repository.getDashboardSummary();
      emit(DashboardLoaded(response));
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }
}
