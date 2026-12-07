import 'package:bloc/bloc.dart';
import 'package:excaui/models/diesel_sale_model.dart';
import 'package:excaui/repo/diesel_sale_repository.dart';
import 'package:meta/meta.dart';

part 'dsale_event.dart';
part 'dsale_state.dart';

class DsaleBloc extends Bloc<DsaleEvent, DsaleState> {
  final DieselSaleRepository repository;

  DsaleBloc({required this.repository}) : super(DsaleInitial()) {
    // 1. Fetch Sales
    on<FetchSalesEvent>((event, emit) async {
      emit(DsaleLoading());
      try {
        final response = await repository.getSales(
          page: event.page,
          limit: event.limit,
        );
        emit(DsaleLoaded(response));
      } catch (e) {
        emit(DsaleFailure(e.toString()));
      }
    });

    // 2. Create Sale
    on<CreateSaleEvent>((event, emit) async {
      emit(DsaleLoading());
      try {
        await repository.createSale(event.sale);
        emit(DsaleActionSuccess('Sale record created successfully'));
        // Data စာရင်း အသစ်ပြန်ပြနိုင်ရန် Fetch ပြန်လုပ်ခြင်း
        add(FetchSalesEvent());
      } catch (e) {
        emit(DsaleFailure(e.toString()));
      }
    });

    // 3. Update Sale
    on<UpdateSaleEvent>((event, emit) async {
      emit(DsaleLoading());
      try {
        await repository.updateSale(event.id, event.sale);
        emit(DsaleActionSuccess('Sale record updated successfully'));
        add(FetchSalesEvent());
      } catch (e) {
        emit(DsaleFailure(e.toString()));
      }
    });

    // 4. Delete Sale
    on<DeleteSaleEvent>((event, emit) async {
      emit(DsaleLoading());
      try {
        await repository.deleteSale(event.id);
        emit(DsaleActionSuccess('Sale record deleted successfully'));
        add(FetchSalesEvent());
      } catch (e) {
        emit(DsaleFailure(e.toString()));
      }
    });
  }
}
