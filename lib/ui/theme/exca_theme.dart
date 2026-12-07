import 'package:flutter/material.dart';

/// ============================================================
///  ExcaHub UI Theme Helpers
///  ပုံအတိုင်း (Mockup) UI အတွက် အသုံးပြုသော အရောင်/စတိုင် များ
/// ============================================================

class ExcaColors {
  // Dark navy header (Appbar) အရောင်
  static const Color navy = Color(0xFF121A2B);
  static const Color navyLight = Color(0xFF1E2740);

  // အဓိက အဝါရောင်
  static const Color yellow = Color(0xFFF5C518);
  static const Color yellowDark = Color(0xFFD9A400);
  static const Color yellowSoft = Color(0xFFFDF2CE); // card bg
  static const Color yellowBorder = Color(0xFFEAD27A);

  // Page background
  static const Color pageBg = Color(0xFFF4F5F7);

  // ငွေကြေး အရောင်များ
  static const Color income = Color(0xFF12A150); // ဝင်ငွေ
  static const Color expense = Color(0xFFE25150); // ကုန်ကျစရိတ်
  static const Color profit = Color(0xFF2F80ED); // အမြတ်
  static const Color pending = Color(0xFFF2994A); // ကျန်ရှိ

  // Card border
  static const Color border = Color(0xFFE3E6EA);
}

/// ကိန်းဂဏန်းများကို ကော်မာခွဲ၍ ပြသသည် (ဥပမာ 3500000 → 3,500,000)
String excaMoney(num value) {
  String str;
  if (value == value.roundToDouble()) {
    str = value.round().toString();
  } else {
    str = value.toString();
  }
  return str.replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (Match m) => '${m[1]},',
  );
}

/// Dark navy Appbar — ပုံအတိုင်း (အဝါရောင် icon + အဖြူခေါင်းစဉ်)
class ExcaHubAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onBack;
  final String? subtitle;
  final bool centerTitle;

  const ExcaHubAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.centerTitle = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: ExcaColors.navy,
      foregroundColor: ExcaColors.yellow,
      elevation: 0,
      centerTitle: centerTitle,
      leading: onBack != null
          ? IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 20),
              onPressed: onBack,
            )
          : null,
      title: subtitle == null
          ? Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                Text(
                  subtitle!,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
    );
  }
}

/// ဖြူရောင် Rounded ကတ်
class ExcaCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color? borderColor;
  final EdgeInsetsGeometry margin;

  const ExcaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color = Colors.white,
    this.borderColor,
    this.margin = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor ?? ExcaColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// အဝါရောင် အလှည့်ကပ်ကတ် (ကုန်ကျစရိတ်/မှတ်စု အစားထိုးကတ်များအတွက်)
class ExcaYellowCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const ExcaYellowCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: ExcaColors.yellowSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ExcaColors.yellowBorder),
      ),
      child: child,
    );
  }
}

/// ထောင်ပြီးဈေးအဝါရောင် ခလုတ်ကြီး (ပုံအတိုင်း အနက်စာလုံး)
class ExcaYellowButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final FontWeight fontWeight;

  const ExcaYellowButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.fontWeight = FontWeight.w800,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ExcaColors.yellow,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: Colors.black87),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: fontWeight,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// စတိုင်ပြု အက်စ်ကွက်လေး (icon) အဝါရောင်နောက်ခံ
class ExcaIconBox extends StatelessWidget {
  final IconData icon;
  final Color bgColor;
  final Color iconColor;
  final double size;

  const ExcaIconBox({
    super.key,
    required this.icon,
    this.bgColor = ExcaColors.yellowSoft,
    this.iconColor = Colors.black87,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: size * 0.5, color: iconColor),
    );
  }
}

/// အခြေအနေ ပြသသည့် Pill
class ExcaStatusPill extends StatelessWidget {
  final String label;
  final Color color;

  const ExcaStatusPill({
    super.key,
    required this.label,
    this.color = ExcaColors.yellow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color == ExcaColors.yellow ? Colors.black87 : Colors.white,
        ),
      ),
    );
  }
}

/// လ/ခုနှစ် ရွေးချယ်ရန် Bar (ပုံအတိုင်း)
class ExcaMonthBar extends StatelessWidget {
  final String label;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  const ExcaMonthBar({
    super.key,
    required this.label,
    this.onPrev,
    this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: ExcaColors.navy,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_left, color: Colors.white30),
            onPressed: onPrev,
          ),
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.left,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_right, color: ExcaColors.yellow),
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}
