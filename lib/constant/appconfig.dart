import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfigUrl {
  // dotenv.get() ကို သုံးပြီး တန်ဖိုးဆွဲထုတ်ပါမယ်
  static String get baseapiV1 =>
      dotenv.env['BASE_URL'] ?? 'https://excava.techservices.trade';

  static String get apiKey => dotenv.env['X_SECRET_KEY'] ?? '';
}
