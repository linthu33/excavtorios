import 'package:bloc/bloc.dart';
import 'package:excaui/models/excavator_res_model.dart';
import 'package:excaui/repo/excavator_repository.dart';
import 'package:meta/meta.dart';
// import 'excavator_repository.dart';
// import 'excavator_res_model.dart';
// import 'excavator_daily_record.dart';

part 'excavator_event.dart';
part 'excavator_state.dart';

class ExcavatorBloc extends Bloc<ExcavatorEvent, ExcavatorState> {
  final ExcavatorRepository repository;

  ExcavatorBloc({required this.repository}) : super(ExcavatorInitial()) {
    // (၁) Read (Fetch)
    on<FetchExcavatorRecords>((event, emit) async {
      emit(ExcavatorLoading());
      try {
        final resModel = await repository.getDailyRecords(
          page: event.page,
          limit: event.limit,
        );
        emit(ExcavatorLoaded(response: resModel));
      } catch (e) {
        emit(ExcavatorError(message: e.toString()));
      }
    });

    // (၂) Create
    on<CreateExcavatorRecord>((event, emit) async {
      emit(ExcavatorLoading());
      try {
        await repository.createRecord(event.record);
        emit(ExcavatorActionSuccess(message: 'Record created successfully.'));
        // Data အသစ်ပြန်ခေါ်မည် (Page 1 ကနေ ပြန်စမည်)
        add(FetchExcavatorRecords());
      } catch (e) {
        emit(ExcavatorError(message: e.toString()));
      }
    });

    // (၃) Update
    on<UpdateExcavatorRecord>((event, emit) async {
      emit(ExcavatorLoading());
      try {
        await repository.updateRecord(event.id, event.record);
        emit(ExcavatorActionSuccess(message: 'Record updated successfully.'));
        add(FetchExcavatorRecords());
      } catch (e) {
        emit(ExcavatorError(message: e.toString()));
      }
    });

    // (၄) Delete
    on<DeleteExcavatorRecord>((event, emit) async {
      emit(ExcavatorLoading());
      try {
        await repository.deleteRecord(event.id);
        emit(ExcavatorActionSuccess(message: 'Record deleted successfully.'));
        add(FetchExcavatorRecords());
      } catch (e) {
        emit(ExcavatorError(message: e.toString()));
      }
    });
  }
}
