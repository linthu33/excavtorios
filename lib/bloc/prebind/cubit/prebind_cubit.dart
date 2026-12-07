import 'package:bloc/bloc.dart';
import 'package:excaui/models/prebind_res_model.dart';
import 'package:excaui/repo/prebind_repo.dart';
import 'package:meta/meta.dart';

part 'prebind_state.dart';

class PrebindCubit extends Cubit<PrebindState> {
  final PrebindRepo _prebindRepo;

  PrebindCubit(this._prebindRepo) : super(PrebindInitial());

  Future<void> fetchPrebindData() async {
    // Loading State ကို စတင် Emit လုပ်ပါမယ်
    emit(PrebindLoading());

    try {
      // Repo မှ fetchData ကို လှမ်းခေါ်ပြီး Data ကို စောင့်ယူပါမယ်
      final prebindResponse = await _prebindRepo.fetchData();

      if (prebindResponse.success == true && prebindResponse.data != null) {
        // Data ရလာရင် Loaded State ကို Data နဲ့တွဲပြီး Emit လုပ်ပါမယ်
        emit(PrebindLoaded(prebindResponse.data!));
      } else {
        emit(PrebindError("Data မရရှိပါ။"));
      }
    } catch (e) {
      // API ခေါ်စဉ် အမှားအယွင်း (သို့) Repo မှ Exception ပစ်ထုတ်လိုက်ပါက ဒီထဲရောက်လာပါမယ်
      emit(PrebindError(e.toString()));
    }
  }
}
