import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';

/// Screen ၈ - လစဉ်လအလိုက်စာရင်း (Monthly Report + Chart)
/// Bloc ကို မဆက်သးရသးပါက ပုံအတိုင်း UI Design သက်သက်သာ
class MonthlyReportPage extends StatefulWidget {
  const MonthlyReportPage({Key? key}) : super(key: key);

  @override
  State<MonthlyReportPage> createState() => _MonthlyReportPageState();
}

class _MonthlyReportPageState extends State<MonthlyReportPage> {
  int _selectedMonth = 7; // July (ပုံအတိုင်း)

  // 📊 Chip tab — 0=စုစုပေါင်း, 1=ဝင်ငွေ, 2=ကုန်ကျစရိတ်
  int _selectedChip = 0;

  // UI Demo Data — Bloc မရှိမတိုင်ခင် (နောက်ပိုင်း Bloc ထည့်သွင်းနိုင်သည်)
  static const List<String> _monthLabels = [
    'ဇန်နဝါရီ', 'ဖေဖော်ဝါရီ', 'မတ်', 'ဧပြီ', 'မေ', 'ဇွန်',
    'ဇူလိုင်', 'ဩဂုတ်', 'စက်တင်ဘာ', 'အောက်တိုဘာ', 'နိုဝင်ဘာ', 'ဒီဇင်ဘာ',
  ];

  final List<double> _income = [12, 20, 28, 14, 38, 20, 44, 30, 25, 18, 35, 40];
  final List<double> _expense = [8, 14, 22, 10, 26, 16, 32, 24, 18, 12, 25, 30];
  final List<double> _profit = [4, 6, 8, 5, 12, 7, 14, 9, 8, 6, 10, 12];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExcaColors.pageBg,
      appBar: const ExcaHubAppBar(title: 'လစဉ်လအလိုက်စာရင်း'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filter Chips — tab အလိုက် chart ပြောင်းမည်
            // (စုစုပေါင်း = ၃ ခုလုံး / ဝင်ငွေ = income bar / ကုန်ကျစရိတ် = expense bar)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildChip('စုစုပေါင်း', 0),
                _buildChip('ဝင်ငွေ', 1),
                _buildChip('ကုန်ကျစရိတ်', 2),
              ],
            ),
            const SizedBox(height: 12),

            // လ ရွေးချယ် Bar
            ExcaMonthBar(
              label: '${_monthLabels[_selectedMonth]} 2026',
              onPrev: _selectedMonth > 0
                  ? _previousMonth
                  : null,
              onNext: _selectedMonth < 11
                  ? _nextMonth
                  : null,
            ),

            // ဝင်ငွေ / ကုန်ကျ / အမြတ် ကတ် ၃ ခု
            Row(
              children: [
                Expanded(
                  child: _buildSummaryTile(
                    'ဝင်ငွေ',
                    '38,500,000',
                    ExcaColors.income,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildSummaryTile(
                    'အထွေထွေစရိတ်',
                    '24,700,000',
                    ExcaColors.expense,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildSummaryTile(
                    'အမြတ်',
                    '13,800,000',
                    ExcaColors.profit,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Bar Chart
            ExcaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selectedChip == 0
                        ? 'ခြုံငုံကြည့်ရှုရန် (ဝင်ငွေ / ကုန်ကျစရိတ် / အမြတ်)'
                        : _selectedChip == 1
                            ? 'ဝင်ငွေ — လအလိုက်'
                            : 'ကုန်ကျစရိတ် — လအလိုက်',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 180,
                    // ClipRect — bar/label များ boundary အပြင်ဘက် မကျော်စေရန်
                    child: ClipRect(
                      child: CustomPaint(
                        painter: _ExcaBarChartPainter(
                          income: _income,
                          expense: _expense,
                          profit: _profit,
                          selectedMonth: _selectedMonth,
                          mode: _selectedChip,
                        ),
                        child: Container(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Legend — Chip tab အလိုက်
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      if (_selectedChip == 0 || _selectedChip == 1)
                        const _LegendDot(
                          color: ExcaColors.income,
                          label: 'ဝင်ငွေ',
                        ),
                      if (_selectedChip == 0 || _selectedChip == 2)
                        const _LegendDot(
                          color: ExcaColors.expense,
                          label: 'ကုန်ကျစရိတ်',
                        ),
                      if (_selectedChip == 0)
                        const _LegendDot(
                          color: ExcaColors.profit,
                          label: 'အမြတ်',
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ကုန်ကျစရိတ်အိုင်တင်များ ခိုင်လုံချက်
            ExcaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // အိုင်တင် Header
                  Text.rich(
                    TextSpan(
                      text: 'ကုန်ကျစရိတ်ရိုးရှင်းချက်',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                      children: [
                        TextSpan(
                          text: '  (စုစုပေါင်း: 24,700,000)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildExpenseRow(
                    Icons.attach_money,
                    ExcaColors.expense,
                    'ဆီဖိုး',
                    12_000_000,
                    0.49,
                  ),
                  _buildExpenseRow(
                    Icons.account_balance_wallet_outlined,
                    ExcaColors.pending,
                    'သယ်ဆောင်ခ',
                    6_000_000,
                    0.24,
                  ),
                  _buildExpenseRow(
                    Icons.build_outlined,
                    ExcaColors.profit,
                    'လည်ပတ်စရိတ်',
                    4_500_000,
                    0.18,
                  ),
                  _buildExpenseRow(
                    Icons.attach_file,
                    ExcaColors.expense,
                    'အခြားစရိတ်များ',
                    1_700_000,
                    0.07,
                  ),
                  _buildExpenseRow(
                    Icons.group_outlined,
                    ExcaColors.profit,
                    'လုပ်အားခ',
                    5_00_000,
                    0.02,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _previousMonth() {
    setState(() => _selectedMonth = (_selectedMonth - 1) % 12);
  }

  void _nextMonth() {
    setState(() => _selectedMonth = (_selectedMonth + 1) % 12);
  }

  Widget _buildChip(String label, int index) {
    final bool selected = _selectedChip == index;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: selected ? Colors.black87 : Colors.grey[700],
      ),
      selectedColor: ExcaColors.yellow,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: selected ? ExcaColors.yellowDark : ExcaColors.border,
        ),
      ),
      onSelected: (_) => setState(() => _selectedChip = index),
    );
  }

  // ချုပ်ကြောင်း တင်တယ် ပြင်ဆင်ချက် ကတ် (ဝင်ငွေ/ကုန်ကျ/အမြတ်)
  Widget _buildSummaryTile(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ExcaColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey[700]),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseRow(
    IconData icon,
    Color color,
    String label,
    num amount,
    double percent,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          ExcaIconBox(icon: icon, size: 30),
          const SizedBox(width: 8),
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '${excaMoney(amount)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '(${(percent * 100).toStringAsFixed(0)}%)',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                FractionallySizedBox(
                  widthFactor: percent.clamp(0.05, 1.0),
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bar Chart Painter — External package မလိုအပ်ဘဲ ဆွဲမည်
class _ExcaBarChartPainter extends CustomPainter {
  final List<double> income;
  final List<double> expense;
  final List<double> profit;
  final int selectedMonth;

  /// Chip tab — 0=စုစုပေါင်း (၃ ခုလုံး), 1=ဝင်ငွေ, 2=ကုန်ကျစရိတ်
  final int mode;

  _ExcaBarChartPainter({
    required this.income,
    required this.expense,
    required this.profit,
    required this.selectedMonth,
    required this.mode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // ⚠️ Fixed width မသုံးပါနဲ့ — ဖန်သားပြင် (screen) ကျယ်လောင်းသလောက်
    // group ၁၂ ခု ကွဲပြားစွာ အတွင်းဝင်ရောက်နိုင်ရန် (dynamic တွက်ချက်မည်)
    const double axisWidth = 30;   // ဘယ်ဘက် Y label နေရာ
    const double topPad = 12;      // အပေါ်ဘက် padding
    const double bottomPad = 20;   // အောက်ဘက် လ အမည် label နေရာ

    final double plotWidth = size.width - axisWidth;
    final double plotHeight = size.height - topPad - bottomPad;
    if (plotWidth <= 0 || plotHeight <= 0) return;
    final double groupWidth = plotWidth / income.length; // ၁၂ ခု အားလုံး ဝင်အောင်

    // Chip tab အလိုက် ပြသမည့် series
    final List<double> visible = switch (mode) {
      1 => income,
      2 => expense,
      _ => [...income, ...expense, ...profit],
    };
    final double maxValue0 =
        visible.reduce((a, b) => a > b ? a : b);
    final double maxValue = maxValue0 <= 0 ? 1 : maxValue0;

    // === Grid Lines + Y Labels (plot area အတွင်းသာ) ===
    final gridPaint = Paint()
      ..color = const Color(0xFFE5E7EB)
      ..strokeWidth = 1;

    final labelStyle = TextStyle(fontSize: 8, color: Colors.grey[500]);

    for (int i = 0; i <= 5; i++) {
      final double y = topPad + plotHeight * (i / 5);
      canvas.drawLine(
        Offset(axisWidth, y),
        Offset(size.width, y),
        gridPaint,
      );
      final label = (maxValue - maxValue * i / 5).round().toString();
      final labelPainter = TextPainter(
        text: TextSpan(text: label, style: labelStyle),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout(maxWidth: axisWidth - 4);
      labelPainter.paint(
        canvas,
        Offset(0, (y - labelPainter.height / 2).clamp(0, size.height)),
      );
    }

    // === Bars — Chip tab အလိုက် ===
    final double barGap = 1.5;
    // စုစုပေါင်း mode — ၃ ခု/group၊ single mode — bar ကျယ်၍ group အတွင်း ဗဟို
    final double slotWidth =
        ((groupWidth - 8) - 2 * barGap) / 3;
    final double singleWidth =
        (groupWidth - 12).clamp(6.0, 40.0).toDouble();

    for (int i = 0; i < income.length; i++) {
      final double x0 = axisWidth + i * groupWidth;
      final bool isHighlighted = i == selectedMonth;

      double barBottom(double v) =>
          topPad + plotHeight - (v / maxValue * plotHeight);

      if (mode == 0) {
        _drawBar(
          canvas,
          x0 + 3,
          barBottom(income[i]),
          slotWidth,
          plotHeight - (barBottom(income[i]) - topPad),
          const Color(0xFF3FAE6E),
          isHighlighted: isHighlighted,
        );
        _drawBar(
          canvas,
          x0 + 3 + slotWidth + barGap,
          barBottom(expense[i]),
          slotWidth,
          plotHeight - (barBottom(expense[i]) - topPad),
          const Color(0xFFE25159),
          isHighlighted: isHighlighted,
        );
        _drawBar(
          canvas,
          x0 + 3 + 2 * (slotWidth + barGap),
          barBottom(profit[i]),
          slotWidth,
          plotHeight - (barBottom(profit[i]) - topPad),
          const Color(0xFFE8A115),
          isHighlighted: isHighlighted,
        );
      } else {
        // ဝင်ငွေ (1) / ကုန်ကျစရိတ် (2) — single series
        final List<double> values = mode == 1 ? income : expense;
        final Color color =
            mode == 1 ? const Color(0xFF3FAE6E) : const Color(0xFFE25159);
        final double y = barBottom(values[i]);
        _drawBar(
          canvas,
          x0 + (groupWidth - singleWidth) / 2,
          y,
          singleWidth,
          plotHeight - (y - topPad),
          color,
          isHighlighted: isHighlighted,
        );
      }

      // === လ အမည် label (အောက်ဘက် boundary အတွင်းသာ) ===
      final monthStyle = TextStyle(
        fontSize: 9,
        color: isHighlighted ? Colors.black : Colors.grey[500],
        fontWeight: isHighlighted ? FontWeight.w700 : FontWeight.w400,
      );
      final monthPainter = TextPainter(
        text: TextSpan(
          text: _monthName(i),
          style: monthStyle,
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout(maxWidth: groupWidth);
      monthPainter.paint(
        canvas,
        Offset(
          x0 + (groupWidth - monthPainter.width) / 2,
          size.height - bottomPad + 4,
        ),
      );
    }
  }

  void _drawBar(
    Canvas canvas,
    double x,
    double bottomY,
    double w,
    double barHeight,
    Color color, {
    bool isHighlighted = false,
  }) {
    final rect = Rect.fromLTWH(x, bottomY - barHeight, w, barHeight);
    final paint = Paint()
      ..color = isHighlighted ? color : color.withOpacity(0.35)
      ..style = PaintingStyle.fill;
    final rrect = RRect.fromRectAndRadius(
      rect,
      const Radius.circular(3),
    );
    canvas.drawRRect(rrect, paint);
  }

  String _monthName(int i) {
    const names = [
      'ဇန်', 'ဖေ', 'မတ်', 'ဧ',
      'မေ', 'ဇွန်', 'ဇူ', 'ဩ',
      'စက်', 'အေ', 'နို', 'ဒီ',
    ];
    return names[i % 12];
  }

  @override
  bool shouldRepaint(_ExcaBarChartPainter oldDelegate) => true;
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 10, color: Colors.grey[700]),
        ),
      ],
    );
  }
}
