import 'package:excaui/ui/login/login_screen.dart';
import 'package:flutter/material.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  // စာသား Animation အတွက် Variable များ
  late final AnimationController _textController;
  late final Animation<int> _textAnimation;
  final String _fullText = 'Excavator';

  @override
  void initState() {
    super.initState();

    // --- Image Animation Code ---
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    _animation = Tween<double>(
      begin: 0.0,
      end: 0.5,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _controller.repeat(reverse: true);

    // --- Text Animation Code ---
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: 1500,
      ), // ကြာချိန်ကို စိတ်ကြိုက် ပြင်နိုင်ပါသည်
    );

    _textAnimation = IntTween(
      begin: 0,
      end: _fullText.length,
    ).animate(_textController);

    // စာသား Animation ကို စတင်ရန်
    _textController.forward();

    // _playBackgroundMusic();

    _fetchVideoDataAndNavigate();
  }

  Future<void> _fetchVideoDataAndNavigate() async {
    try {
      // ဤနေရာတွင် ၃ စက္ကန့်အစား ၅ စက္ကန့် (သို့မဟုတ်) မိမိလိုချင်သော အချိန်ကို ပြောင်းထည့်ပါ
      await Future.delayed(const Duration(seconds: 10));

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LoginScreen()),
      );
    } catch (e) {
      debugPrint("Error fetching data: $e");
    }
  }

  /* Future<void> _playBackgroundMusic() async {
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    await _audioPlayer.play(AssetSource('audio/bg_music.mp3'));
  } */

  @override
  void dispose() {
    _controller.dispose();
    _textController.dispose(); // Text Controller ကို ဖျက်ရန်

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final imageSize = screenWidth * 0.384;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0F2015), Color(0xFF050B07)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo Animation
                Container(
                  width: imageSize, // 180 အစား imageSize ထည့်ပါ
                  height: imageSize, // 180 အစား imageSize ထည့်ပါ

                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    // အရောင်အစား Gradient ကို ပြောင်းထည့်လိုက်ပါ
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF0F2015), Color(0xFF050B07)],
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(imageSize / 2),
                    child: FadeTransition(
                      opacity: _animation,
                      child: Image.asset(
                        'assets/images/logo.png',
                        fit: BoxFit.cover,
                        width: imageSize,
                        height: imageSize,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: imageSize,
                            height: imageSize,
                            // ဒီနေရာမှာ အပြင်က background အရောင်နဲ့ လိုက်ဖက်မယ့် အရောင်ကို ပြောင်းပေးလိုက်ပါ
                            color: const Color(0xFF0F2015),
                            child: const Icon(
                              Icons.image_not_supported,
                              color: Color(0xFFD4AF37),
                              size: 50,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // Text Animation ပြောင်းလဲထားသော အပိုင်း
                AnimatedBuilder(
                  animation: _textAnimation,
                  builder: (context, child) {
                    // _fullText ထဲမှ အက္ခရာများကို အတိုးအလျှော့ပေါ်မူတည်၍ ဖြတ်ယူပြသပါမည်
                    String currentText = _fullText.substring(
                      0,
                      _textAnimation.value,
                    );
                    return Text(
                      currentText,
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    );
                  },
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
