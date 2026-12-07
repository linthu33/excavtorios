import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// 🌍 Project Location အတွက် — Google Maps / Bing Maps ကို
/// **external app** အနေနှင့် ဖွင့်မည် (အခမဲ့ — API cost မရှိ)။
/// နေရာရွေး၍ "Share → Copy link" လုပ်ပြီး Location Link (URL) ကို
/// field ထဲ ပြန် paste ထည့်ရမည် (in-app auto map မသုံးပါ)။
class LocationPickerHelper {
  LocationPickerHelper._();

  static Future<void> showMapLinkChooser(
    BuildContext context,
    TextEditingController controller,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '🗺️ နေရာ Link (URL) ယူမည်',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  '၁။ Google / Bing Maps ဖွင့်၍ အလုပ်လုပ်နေသော နေရာကို ရှာပါ\n'
                  '၂။ နေရာကို နှိပ်ပြီး "Share" → "Copy link" ကို ရွေးပါ\n'
                  '၃။ Project Location field ထဲ paste လုပ်ပါ',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _mapOptionButton(
                        icon: Icons.travel_explore,
                        label: 'Google Maps',
                        color: const Color(0xFF4285F4),
                        onTap: () => _launch(
                          sheetCtx,
                          'https://www.google.com/maps',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _mapOptionButton(
                        icon: Icons.public,
                        label: 'Bing Maps',
                        color: const Color(0xFF008373),
                        onTap: () => _launch(
                          sheetCtx,
                          'https://www.bing.com/maps',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Copied link ကို တိုက်ရိုက် field ထဲ ထည့်ပေးမည်
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final data = await Clipboard.getData('text/plain');
                      final text = data?.text?.trim() ?? '';
                      if (text.isNotEmpty) {
                        controller.text = text;
                        if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                      }
                    },
                    icon: const Icon(Icons.content_paste, size: 16),
                    label: const Text('Copied Link ကို ထည့်မည်'),
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.pop(sheetCtx),
                    child: Text(
                      'ပိတ်မည်',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Record card ပေါ်က location link ကို external browser မှာ အသစ်ဖွင့်မည်။
  /// URL မဟုတ်သော စာသားဆိုလျှင် Google Maps search အဖြစ် ဖွင့်ပေးမည်။
  static Uri? parseLocationUri(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return null;
    final candidate =
        text.startsWith('http://') || text.startsWith('https://')
            ? text
            : 'https://$text';
    final uri = Uri.tryParse(candidate);
    if (uri == null || uri.host.isEmpty) return null;
    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
    return uri;
  }

  static bool isLocationLink(String raw) => parseLocationUri(raw) != null;

  static Future<void> openLocationLink(BuildContext context, String raw) async {
    final Uri? uri = parseLocationUri(raw);
    final target = uri ??
        Uri.parse(
          'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(raw.trim())}',
        );
    try {
      final bool ok = await launchUrl(
        target,
        mode: LaunchMode.externalApplication,
      );
      if (!ok && context.mounted) _showError(context);
    } catch (_) {
      if (context.mounted) _showError(context);
    }
  }

  static Future<void> _launch(BuildContext sheetCtx, String url) async {
    final Uri uri = Uri.parse(url);
    try {
      final bool ok =
          await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) _showError(sheetCtx);
    } catch (_) {
      _showError(sheetCtx);
    }
  }

  static void _showError(BuildContext ctx) {
    ScaffoldMessenger.of(ctx).showSnackBar(
      const SnackBar(
        content: Text(
          'Map ဖွင့်ရန် မအောင်မြင်ပါ — Google Maps / Bing Maps သို့ browser တပ်ဆင်ထားပါ။',
        ),
        backgroundColor: Colors.orange,
      ),
    );
  }

  static Widget _mapOptionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: Colors.white),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
