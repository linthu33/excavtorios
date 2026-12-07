part of 'excavator_bloc.dart';

@immutable
sealed class ExcavatorEvent {}

class FetchExcavatorRecords extends ExcavatorEvent {
  final int page;
  final int limit;
  FetchExcavatorRecords({this.page = 1, this.limit = 10});
}

class CreateExcavatorRecord extends ExcavatorEvent {
  final ExcavatorDailyRecord record;
  CreateExcavatorRecord({required this.record});
}

class UpdateExcavatorRecord extends ExcavatorEvent {
  final String id;
  final ExcavatorDailyRecord record;
  UpdateExcavatorRecord({required this.id, required this.record});
}

class DeleteExcavatorRecord extends ExcavatorEvent {
  final String id;
  DeleteExcavatorRecord({required this.id});
}
