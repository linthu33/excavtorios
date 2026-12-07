import 'package:bloc/bloc.dart';
import 'package:excaui/repo/diesel_purchase_repository.dart';
import 'package:meta/meta.dart';
import 'package:excaui/models/diesel_purchase_model.dart';

part 'dpurchase_event.dart';
part 'dpurchase_state.dart';

class DpurchaseBloc extends Bloc<DpurchaseEvent, DpurchaseState> {
  final DieselPurchaseRepository repository;

  DpurchaseBloc({required this.repository}) : super(DpurchaseInitial()) {
    on<FetchPurchasesEvent>((event, emit) async {
      emit(DpurchaseLoading());
      try {
        final response = await repository.getPurchases(
          page: event.page,
          limit: event.limit,
        );
        emit(DpurchaseLoaded(response));
      } catch (e) {
        emit(DpurchaseFailure(e.toString()));
      }
    });

    on<CreatePurchaseEvent>((event, emit) async {
      emit(DpurchaseLoading());
      try {
        await repository.createPurchase(event.purchase);
        emit(DpurchaseActionSuccess('ဒီဇယ် အဝယ်စာရင်း အသစ်ထည့်သွင်းပြီးပါပြီ'));
        add(FetchPurchasesEvent());
      } catch (e) {
        emit(DpurchaseFailure(e.toString()));
      }
    });

    on<UpdatePurchaseEvent>((event, emit) async {
      emit(DpurchaseLoading());
      try {
        await repository.updatePurchase(event.id, event.purchase);
        emit(DpurchaseActionSuccess('ဒီဇယ် အဝယ်စာရင်း ပြင်ဆင်ပြီးပါပြီ'));
        add(FetchPurchasesEvent());
      } catch (e) {
        emit(DpurchaseFailure(e.toString()));
      }
    });

    on<DeletePurchaseEvent>((event, emit) async {
      emit(DpurchaseLoading());
      try {
        await repository.deletePurchase(event.id);
        emit(DpurchaseActionSuccess('ဒီဇယ် အဝယ်စာရင်း ဖျက်ကူးပြီးပါပြီ'));
        add(FetchPurchasesEvent());
      } catch (e) {
        emit(DpurchaseFailure(e.toString()));
      }
    });
  }
}
