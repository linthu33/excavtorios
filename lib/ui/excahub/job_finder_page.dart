import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';

/// အလုပ်ရှာရန် နှင့် တည်နေရာ (Job Finder & Locations)
/// ပုံအတိုင်း (Screen ၆) Design — ဒေတာများကို နောက်ပိုင်း API/Bloc ချိတ်ဆက်ရန်
class JobFinderPage extends StatefulWidget {
  const JobFinderPage({Key? key}) : super(key: key);

  @override
  State<JobFinderPage> createState() => _JobFinderPageState();
}

class _JobFinderPageState extends State<JobFinderPage> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedType = 0;
  String _selectedLocation = 'အားလုံး';

  static const List<String> _typeLabels = [
    'အားလုံး',
    'မြေတူးခြင်း',
    'လမ်းဖောက်ခြင်း',
    'ဆောက်လုပ်ရေး',
    'ရိတ်သိမ်းခြင်း',
  ];

  static const List<String> _locations = [
    'အားလုံး',
    'လမ်းမတော်',
    'မြောက်ပိုင်း',
    'ရန်ကုန်',
    'မန္တလေး',
  ];

  // Demo Job Data — နောက်ပိုင်း API/Bloc မှ ရယူမည်
  final List<Map<String, dynamic>> _jobs = [
    {
      'type': 'မြေတူးခြင်း',
      'title': 'မြေတူးခြင်း အလုပ်များ',
      'location': 'လမ်းမတော် (မြောက်ပိုင်း)',
      'workDays': '20 ရက်',
      'remainDays': '10 ရက်',
      'imageUrl':
          'https://images.unsplash.com/photo-1581094794329-c8112a89af12?w=400',
    },
    {
      'type': 'လမ်းဖောက်ခြင်း',
      'title': 'လမ်းဖောက်ခြင်း အလုပ်များ',
      'location': 'မြောက်ပိုင်း (တာဝန်)',
      'workDays': '13-20 ရက်',
      'remainDays': '5 ရက်',
      'imageUrl':
          'https://images.unsplash.com/photo-1504307651254-35678f36fdec?w=400',
    },
    {
      'type': 'ဆောက်လုပ်ရေး',
      'title': 'ဆောက်လုပ်ရေး အလုပ်များ',
      'location': 'ရန်ကုန် (ရှေ့ပိုင်း)',
      'workDays': '8-20 ရက်',
      'remainDays': '15 ရက်',
      'imageUrl':
          'https://images.unsplash.com/photo-1541888946425-d81bb19240f5?w=400',
    },
    {
      'type': 'မြေတူးခြင်း',
      'title': 'ကျောက်ကျင်းခြင်း အလုပ်များ',
      'location': 'မန္တလေး (တောင်ပိုင်း)',
      'workDays': '12 ရက်',
      'remainDays': '6 ရက်',
      'imageUrl':
          'https://images.unsplash.com/photo-1516937941344-00b4e0337582?w=400',
    },
  ];

  List<Map<String, dynamic>> get _filteredJobs {
    final query = _searchController.text.trim().toLowerCase();
    return _jobs.where((job) {
      final bool matchQuery = query.isEmpty ||
          job['title'].toLowerCase().contains(query) ||
          job['location'].toLowerCase().contains(query) ||
          job['type'].toLowerCase().contains(query);

      final bool matchType =
          _selectedType == 0 || job['type'] == _typeLabels[_selectedType];
      final bool matchLocation = _selectedLocation == 'အားလုံး' ||
          job['location'].contains(_selectedLocation);

      return matchQuery && matchType && matchLocation;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jobs = _filteredJobs;

    return Scaffold(
      backgroundColor: ExcaColors.pageBg,
      appBar: const ExcaHubAppBar(
        title: 'အလုပ်ရှာရန် / တည်နေရာ',
        subtitle: 'စက်အလုပ်များ ရှာဖွေခြင်းနှင့် တည်နေရာများ',
      ),
      body: Column(
        children: [
          // Search + တည်နေရာ ရွေးချယ်ရန်
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'အလုပ်၊ တည်နေရာ ရှာဖွေပါ...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      filled: true,
                      fillColor: ExcaColors.pageBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // တည်နေရာ ရွေးချယ်ရန်
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: ExcaColors.yellowSoft,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: ExcaColors.yellowBorder),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedLocation,
                      icon: const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: ExcaColors.yellowDark,
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black87,
                        fontWeight: FontWeight.w700,
                      ),
                      items: _locations
                          .map(
                            (l) => DropdownMenuItem(
                              value: l,
                              child: Text(l),
                            ),
                          )
                          .toList(),
                      onChanged: (l) =>
                          setState(() => _selectedLocation = l ?? 'အားလုံး'),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Filter Chips
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: List.generate(_typeLabels.length, (i) {
                final selected = i == _selectedType;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(_typeLabels[i]),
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
                        color: selected
                            ? ExcaColors.yellowDark
                            : ExcaColors.border,
                      ),
                    ),
                    onSelected: (_) => setState(() => _selectedType = i),
                  ),
                );
              }),
            ),
          ),

          // Job Cards
          Expanded(
            child: jobs.isEmpty
                ? Center(
                    child: Text(
                      'ရှာဖွေမှုနှင့်ကိုက်ညီသော အလုပ်မရှိပါ။',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 6, bottom: 20),
                    itemCount: jobs.length,
                    itemBuilder: (context, index) {
                      final job = jobs[index];
                      return _buildJobCard(job);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobCard(Map<String, dynamic> job) {
    return ExcaCard(
      color: ExcaColors.yellowSoft,
      borderColor: ExcaColors.yellowBorder,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ဓာတ်ပုံ Thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 84,
              height: 84,
              color: Colors.white,
              child: Image.network(
                job['imageUrl'],
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Center(
                  child: Icon(
                    Icons.construction,
                    size: 30,
                    color: Colors.grey[400],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Type Pill + Title
                Row(
                  children: [
                    ExcaStatusPill(label: job['type']),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        job['title'],
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // တည်နေရာ
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: Colors.black54,
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        job['location'],
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // စက်လည်ပတ်ချိန် / ကျန်ရက်
                Row(
                  children: [
                    const Icon(
                      Icons.timer_outlined,
                      size: 13,
                      color: Colors.black45,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'စက်လည်ပတ်ချိန်: ${job['workDays']}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[700],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'ကျန်ရက်: ${job['remainDays']}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: ExcaColors.pending,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // အသေးစိတ် Button
                SizedBox(
                  width: double.infinity,
                  child: ExcaYellowButton(
                    label: 'အသေးစိတ်ကြည့်မည်',
                    fontWeight: FontWeight.w800,
                    onTap: () => _showJobDetail(job),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Job Detail Bottom Sheet (UI သက်သက်)
  void _showJobDetail(Map<String, dynamic> job) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ExcaStatusPill(label: job['type']),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      job['title'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildDetailLine(
                Icons.location_on_outlined,
                'တည်နေရာ',
                job['location'],
              ),
              _buildDetailLine(
                Icons.timer_outlined,
                'စက်လည်ပတ်ချိန်',
                job['workDays'],
              ),
              _buildDetailLine(
                Icons.event_busy,
                'ကျန်ရှိသောရက်',
                job['remainDays'],
              ),
              _buildDetailLine(
                Icons.attach_money,
                'လစဉ်အမြတ်အစွန်း',
                'သဘောတူညီမှုအလိုက်',
              ),
              const SizedBox(height: 16),
              ExcaYellowButton(
                icon: Icons.check_circle_outline,
                label: 'ဤအလုပ်ကို ရွေးချယ်မည်',
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${job['title']} ကို ရွေးချယ်ပြီးပါပြီ (Booking Logic နောက်ပိုင်း ချိတ်ဆက်ရမည်)',
                      ),
                      backgroundColor: ExcaColors.navy,
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailLine(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 17, color: Colors.black54),
          const SizedBox(width: 8),
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[700]),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Colors.black87,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
