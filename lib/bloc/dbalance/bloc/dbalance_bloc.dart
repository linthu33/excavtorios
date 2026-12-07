import 'package:bloc/bloc.dart';
import 'package:excaui/repo/diesel_balance_repository.dart';
import 'package:meta/meta.dart';
import 'package:excaui/models/diesel_balance_model.dart';

part 'dbalance_event.dart';
part 'dbalance_state.dart';

class DbalanceBloc extends Bloc<DbalanceEvent, DbalanceState> {
  final DieselBalanceRepository repository;

  DbalanceBloc({required this.repository}) : super(DbalanceInitial()) {
    on<FetchBalancesEvent>((event, emit) async {
      emit(DbalanceLoading());
      try {
        final response = await repository.getBalances(
          page: event.page,
          limit: event.limit,
        );
        emit(DbalanceLoaded(response));
      } catch (e) {
        emit(DbalanceFailure(e.toString()));
      }
    });

    on<CreateBalanceEvent>((event, emit) async {
      emit(DbalanceLoading());
      try {
        await repository.createBalance(event.balance);
        emit(
          DbalanceActionSuccess('ဒီဇယ် လက်ကျန်စာရင်း အသစ်ထည့်သွင်းပြီးပါပြီ'),
        );
        add(FetchBalancesEvent());
      } catch (e) {
        emit(DbalanceFailure(e.toString()));
      }
    });

    on<UpdateBalanceEvent>((event, emit) async {
      emit(DbalanceLoading());
      try {
        await repository.updateBalance(event.id, event.balance);
        emit(DbalanceActionSuccess('ဒီဇယ် လက်ကျန်စာရင်း ပြင်ဆင်ပြီးပါပြီ'));
        add(FetchBalancesEvent());
      } catch (e) {
        emit(DbalanceFailure(e.toString()));
      }
    });

    on<DeleteBalanceEvent>((event, emit) async {
      emit(DbalanceLoading());
      try {
        await repository.deleteBalance(event.id);
        emit(DbalanceActionSuccess('ဒီဇယ် လက်ကျန်စာရင်း ဖျက်ကူးပြီးပါပြီ'));
        add(FetchBalancesEvent());
      } catch (e) {
        emit(DbalanceFailure(e.toString()));
      }
    });
  }
}
