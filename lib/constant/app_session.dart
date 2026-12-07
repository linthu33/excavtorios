import 'package:shared_preferences/shared_preferences.dart';

/// 🔐 AppSession — လက်ရှိ Login ဝင်ထားသော user ၏ id ကို မှတ်သားရန်
/// Backend (excaapi) က owner data isolation လုပ်ရာတွင် x-user-id header
/// ဖြင့် ဖတ်ရှုသည်။ Login/Register အောင်မြင်လျှင် setUserId()၊
/// Logout လုပ်လျှင် clear() ခေါ်ရမည်။
class AppSession {
  static const String _prefKey = 'exca_user_id';

  /// လက်ရှိ user id (login မဝင်ရသေးလျှင် null)
  static String? userId;

  /// App စတင်ချိန်တွင် ခေါ်ရမည် — main() ထဲမှ
  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getString(_prefKey);
    } catch (_) {
      userId = null;
    }
  }

  /// Login / Register အောင်မြင်လျှင် ခေါ်ရမည်
  static Future<void> setUserId(String id) async {
    userId = id;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, id);
    } catch (_) {}
  }

  /// Logout လုပ်လျှင် ခေါ်ရမည်
  static Future<void> clear() async {
    userId = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefKey);
    } catch (_) {}
  }
}
