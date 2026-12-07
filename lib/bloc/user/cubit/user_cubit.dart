import 'package:bloc/bloc.dart';
import 'package:excaui/constant/app_session.dart';
import 'package:excaui/models/user_model.dart';
import 'package:excaui/repo/user_repo.dart';
import 'package:meta/meta.dart';

part 'user_state.dart';

class UserCubit extends Cubit<UserState> {
  final UserRepository userRepository;

  // Constructor တွင် Repository ကို တောင်းခံခြင်း
  UserCubit({required this.userRepository}) : super(UserInitial());
  // --- Register လုပ်မည့် Function ---
  Future<void> registerUser({
    required String username,
    required String password,
    required String name,
    String role = 'owner',
  }) async {
    emit(UserLoading());
    try {
      final User user = await userRepository.register(
        username: username,
        password: password,
        name: name,
        role: role,
      );
      emit(UserLoaded(user: user));
      // 🔐 Register မှာ session မထားပါနဲ့ — Admin ခွင့်ပြုပြီးမှ login ဝင်ရမည်
      // (AppSession ကို loginUser() မှာ သာ သတ်မှတ်မည်)
    } catch (e) {
      emit(UserError(message: e.toString()));
    }
  }

  // --- Login ဝင်မည့် Function ---
  Future<void> loginUser({
    required String username,
    required String password,
  }) async {
    emit(UserLoading());
    try {
      final User user = await userRepository.login(
        username: username,
        password: password,
      );
      emit(UserLoaded(user: user));
      // 🔐 Owner isolation — backend ကို x-user-id ပို့နိုင်ရန် user id မှတ်မည်
      if (user.id != null) await AppSession.setUserId(user.id!);
    } catch (e) {
      emit(UserError(message: e.toString()));
    }
  }

  // --- Logout ထွက်မည့် Function (လိုအပ်ပါက) ---
  void logout() {
    emit(UserInitial());
    // 🔐 Owner isolation — session ကို ဖျက်မည် (x-user-id မပို့တော့မည်)
    AppSession.clear();
    // ဒီနေရာမှာ Token တွေဖျက်တာမျိုး လုပ်နိုင်ပါတယ်
  }

  Future<void> fetchUserData(String userId) async {
    emit(UserLoading()); // Loading state ကို အရင်ထုတ်ပေးမည်

    try {
      // Repository မှတဆင့် API ခေါ်မည်
      final User user = await userRepository.getUser(userId);

      emit(
        UserLoaded(user: user),
      ); // အောင်မြင်ပါက Data ကို State အနေဖြင့် ထုတ်ပေးမည်
    } catch (e) {
      emit(
        UserError(message: e.toString()),
      ); // Error တက်ပါက Error message ကို ထုတ်ပေးမည်
    }
  }
}
