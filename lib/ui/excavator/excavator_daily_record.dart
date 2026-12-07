import 'package:excaui/models/rental_models.dart';
import 'package:excaui/repo/rental_repositories.dart';
import 'package:excaui/ui/excahub/job_finder_page.dart';
import 'package:excaui/ui/excahub/machine_detail_page.dart';
import 'package:excaui/ui/excavator/edit_record_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:excaui/bloc/excavator/bloc/excavator_bloc.dart';
import 'package:excaui/models/excavator_res_model.dart';
import 'package:excaui/ui/excavator/create_record_screen.dart';
import 'package:excaui/ui/excavator/excavator_expandable_card.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:url_launcher/url_launcher.dart';

class ExcavatorRecordListScreen extends StatefulWidget {
  const ExcavatorRecordListScreen({Key? key}) : super(key: key);

  @override
  State<ExcavatorRecordListScreen> createState() =>
      _ExcavatorRecordListScreenState();
}

class _ExcavatorRecordListScreenState extends State<ExcavatorRecordListScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  int _currentPage = 1;
  int _totalPages = 1;
  bool _isLoadingMore = false;
  int _selectedFilter = 0; // 0 = အားလုံး, 1 = ပေးပြီး, 2 = ကျန်ရှိ, 3 = အမြတ်
  List<ExcavatorDailyRecord> _recordsList = [];

  // 🗺️ အလုပ်လုပ်နေသော စက်များ (Machine collection မှ) — Map တည်နေရာ
  late Future<List<MachineItem>> _workingMachinesFuture;
  static const LatLng _myanmarCenter = LatLng(16.8409, 96.1735);

  // 🗺️ Google Map ကို အပြင်ဘက် (browser/app) တွင် ချက်ချင်း ဖွင့်မည်
  // (in-app map မသုံးနိုင် — API billing ကုန်မို့)
  Future<void> _openGoogleMap(double lat, double lng) async {
    final uri = Uri.parse('https://www.google.com/maps?q=$lat,$lng');
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // launch မရပါက clipboard ထဲ copy ပြီး သုံးသူက paste လုပ်နိုင်မည်
      // (web မှာ browser က popup ပိတ်ထားနိုင်သည်)
    }
  }

  static const List<String> _filterLabels = [
    'အားလုံး',
    'ပေးပြီး',
    'အကြွေးကျန်',
    'စရိတ်ပါ',
    'မှတ်ချက်ရှိ',
  ];

  @override
  void initState() {
    super.initState();
    _fetchRecords();
    _scrollController.addListener(_onScroll);
    _workingMachinesFuture = MachineRepository().fetchMachines(
      status: 'working',
    );
  }

  void _fetchRecords({int page = 1}) {
    context.read<ExcavatorBloc>().add(
      FetchExcavatorRecords(page: page, limit: 10),
    );
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoadingMore &&
        _currentPage < _totalPages) {
      setState(() => _isLoadingMore = true);
      _currentPage++;
      _fetchRecords(page: _currentPage);
    }
  }

  Future<void> _onRefresh() async {
    _currentPage = 1;
    _recordsList.clear();
    _fetchRecords(page: 1);
    // အလုပ်လုပ်နေသော စက်များကိုလည်း ပြန်ဆွဲမည်
    _workingMachinesFuture = MachineRepository().fetchMachines(
      status: 'working',
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // Local filter (Bloc logic မထိခြင်း၊ UI အတွက်သာ)
  List<ExcavatorDailyRecord> get _filteredRecords {
    final query = _searchController.text.trim().toLowerCase();
    return _recordsList.where((r) {
      final bool matchQuery = query.isEmpty ||
          r.machine.machineName.toLowerCase().contains(query) ||
          r.transactionId.toLowerCase().contains(query) ||
          r.projectLocation.toLowerCase().contains(query) ||
          r.operatorName.toLowerCase().contains(query);

      bool matchFilter = true;
      switch (_selectedFilter) {
        case 1: // ပေးပြီး
          matchFilter = r.receivableAmount == 0;
          break;
        case 2: // အကြွေးကျန်
          matchFilter = r.receivableAmount > 0;
          break;
        case 3: // စရိတ်ပါ
          matchFilter = r.dieselCost + r.otherExpenses > 0;
          break;
        case 4: // မှတ်ချက်ရှိ
          matchFilter = r.remark.isNotEmpty;
          break;
      }
      return matchQuery && matchFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredRecords;

    return Scaffold(
      backgroundColor: ExcaColors.pageBg,
      appBar: const ExcaHubAppBar(
        title: 'အလုပ်အစာရင်းရှင် နေ့စဉ်စာရင်းငယ်',
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'excavator_fab', // Hero tag ထပ်ခြင်းပြဿနာကို ဖြေရှင်းရန်
        backgroundColor: ExcaColors.yellow,
        foregroundColor: Colors.black87,
        icon: const Icon(Icons.add),
        label: const Text(
          'အသစ်',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<ExcavatorBloc>(),
                child: const CreateRecordScreen(),
              ),
            ),
          );
          _onRefresh();
        },
      ),
      body: BlocConsumer<ExcavatorBloc, ExcavatorState>(
        listener: (context, state) {
          if (state is ExcavatorActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
            _onRefresh();
          } else if (state is ExcavatorError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is ExcavatorLoaded) {
            setState(() {
              _isLoadingMore = false;
              // API မှပြန်လာသော pagination object အပေါ်မူတည်၍ ပြင်ဆင်ပါ
              _totalPages = state.response.pagination?.totalPages ?? 1;
              if (state.response.pagination?.currentPage == 1) {
                _recordsList = List.from(state.response.data);
              } else {
                _recordsList.addAll(state.response.data);
              }
            });
          }
        },
        builder: (context, state) {
          if (state is ExcavatorLoading && _recordsList.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_recordsList.isEmpty) {
            return const Center(child: Text('မှတ်တမ်းများ မရှိသေးပါ။'));
          }

          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: Column(
              children: [
                // Search Bar + Filter Chips
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          style: const TextStyle(fontSize: 13),
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: 'စက်တင်ရှာဖွေမှု၊ အလုပ်အကြောင်း ရှာဖွေပါ...',
                            prefixIcon: const Icon(Icons.search, size: 20),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 10,
                            ),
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
                      // အလုပ်ရှာရန် နှင့် တည်နေရာ (Job Finder)
                      Container(
                        decoration: BoxDecoration(
                          color: ExcaColors.yellow,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: ExcaColors.yellowDark),
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.travel_explore,
                            size: 20,
                            color: Colors.black87,
                          ),
                          tooltip: 'အလုပ်ရှာရန် နှင့် တည်နေရာ',
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const JobFinderPage(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // စက်အသေးစိတ် (Machine Detail) သို့ Icon Button
                      Container(
                        decoration: BoxDecoration(
                          color: ExcaColors.yellowSoft,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: ExcaColors.yellowBorder),
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.precision_manufacturing,
                            size: 20,
                            color: Colors.black87,
                          ),
                          tooltip: 'စက်အသေးစိတ်ကြည့်မည်',
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MachineDetailPage(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: List.generate(_filterLabels.length, (i) {
                      final selected = i == _selectedFilter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(_filterLabels[i]),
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
                          onSelected: (_) =>
                              setState(() => _selectedFilter = i),
                        ),
                      );
                    }),
                  ),
                ),
                // 🗺️ အလုပ်လုပ်နေသော စက်များ — တည်နေရာ Map (expand/collapse)
                _buildWorkingMachinesMap(),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Text(
                            'ရှာဖွေမှုနှင့်ကိုက်ညီသော မှတ်တမ်းမရှိပါ။',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.only(bottom: 90),
                          itemCount:
                              filtered.length + (_isLoadingMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == filtered.length) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }

                            final item = filtered[index];

                            return ExcavatorExpandableCard(
                              record: item,
                              // "စရိတ်ပါ" filter နှိပ်ထားလျှင် — စရိတ်ဆိုင်ရာ
                              // field များသာ ပြသမည်
                              expenseView: _selectedFilter == 3,
                              onEdit: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BlocProvider.value(
                                      value: context.read<ExcavatorBloc>(),
                                      child: EditRecordScreen(
                                        record: item,
                                      ),
                                    ),
                                  ),
                                );
                                _onRefresh();
                              },
                              onDelete: () {
                                _showDeleteDialog(context, item.id);
                              },
                              // ငွေထပ်ဖြည့်ပြီးလျှင် — list ကို ပြန်ဆွဲမည်
                              onPaymentAdded: _onRefresh,
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ==========================================
  // 🗺️ အလုပ်လုပ်နေသော စက်များ — တည်နေရာ Map + စက်စာရင်း
  // Machine collection (GET /api/machines?status=working) မှ ယူမည်
  // စက်အရေအတွက် မည်မျှများစွာဖြစ်စေ — အားလုံး Map ပေါ်တွင် ပြမည်
  // ==========================================
  Widget _buildWorkingMachinesMap() {
    return Container(
      color: Colors.white,
      child: FutureBuilder<List<MachineItem>>(
        future: _workingMachinesFuture,
        builder: (context, snapshot) {
          final machines = snapshot.data ?? const <MachineItem>[];
          final withCoords = machines
              .where((m) => m.latitude != null && m.longitude != null)
              .toList();

          LatLng initialCenter = _myanmarCenter;
          if (withCoords.isNotEmpty) {
            initialCenter = LatLng(
              withCoords.first.latitude!.toDouble(),
              withCoords.first.longitude!.toDouble(),
            );
          }

          return Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 12),
              title: Row(
                children: [
                  const Icon(
                    Icons.map_outlined,
                    size: 18,
                    color: ExcaColors.yellowDark,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'အလုပ်လုပ်နေသော စက်များ (${machines.length} စီး) — တည်နေရာ',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
              iconColor: Colors.grey,
              children: [
                if (machines.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      'အလုပ်လုပ်နေသော စက် မရှိပါ။',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  )
                else ...[
                  // Map — lat/lng ရှိသော စက်အားလုံး၏ marker
                  if (withCoords.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          height: 220,
                          child: FlutterMap(
                            options: MapOptions(
                              initialCenter: initialCenter,
                              initialZoom: 13,
                              // 🗺️ Map ကို နှိပ်လျှင် Google Map တွင် ချက်ချင်း ဖွင့်မည်
                              onTap: (tapPos, latlng) =>
                                  _openGoogleMap(latlng.latitude, latlng.longitude),
                            ),
                            children: [
                              TileLayer(
                                urlTemplate:
                                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: 'com.excahub.app',
                              ),
                              MarkerLayer(
                                markers: withCoords
                                    .map(
                                      (m) => Marker(
                                        point: LatLng(
                                          m.latitude!.toDouble(),
                                          m.longitude!.toDouble(),
                                        ),
                                        width: 90,
                                        height: 50,
                                        // 🗺️ Marker ကို နှိပ်လျှင် — ထိုစက်၏ တည်နေရာကို
                                        // Google Map တွင် ချက်ချင်း ဖွင့်မည်
                                        child: GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTap: () => _openGoogleMap(
                                            m.latitude!.toDouble(),
                                            m.longitude!.toDouble(),
                                          ),
                                          child: Column(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: ExcaColors.yellow,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: ExcaColors.yellowDark,
                                                  ),
                                                ),
                                                child: Text(
                                                  m.machineName,
                                                  style: const TextStyle(
                                                    fontSize: 9,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const Icon(
                                                Icons.location_on,
                                                size: 18,
                                                color: ExcaColors.expense,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                  // 🗺️ အသုံးပြုညွှန်း — Map/marker နှိပ်လျှင် Google Map ဖွင့်မည်
                  if (withCoords.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                      child: Text(
                        'Map နှင့် စက် marker များကို နှိပ်ပါက Google Map တွင် ချက်ချင်း ဖွင့်ပါမည်။',
                        style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                      ),
                    ),
                  // lat/lng မရှိသော စက်များအတွက် သတိပေးချက်
                  if (withCoords.length < machines.length)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                      child: Text(
                        'စက် ${(machines.length - withCoords.length)} စီးတွင် Map တည်နေရာ (lat/lng) မရှိသေးပါ — စက်စီမံခန့်ခွဲမှုမှ ထည့်သွင်းနိုင်သည်။',
                        style:
                            TextStyle(fontSize: 10, color: Colors.grey[600]),
                      ),
                    ),
                  // စက်အားလုံး စာရင်း (အလျားလိုက် chips)
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: machines.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final m = machines[index];
                        final bool hasCoords =
                            m.latitude != null && m.longitude != null;
                        return Chip(
                          avatar: Icon(
                            hasCoords ? Icons.location_on : Icons.help_outline,
                            size: 14,
                            color: hasCoords
                                ? ExcaColors.expense
                                : Colors.grey,
                          ),
                          label: Text(m.machineName),
                          labelStyle: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                          backgroundColor: ExcaColors.yellowSoft,
                          side: const BorderSide(
                            color: ExcaColors.yellowBorder,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('မှတ်တမ်းဖျက်ရန်'),
        content: const Text('ဤမှတ်တမ်းကို ဖျက်ရန် သေချာပါသလား?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('မလုပ်တော့ပါ'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<ExcavatorBloc>().add(DeleteExcavatorRecord(id: id));
            },
            child: const Text('ဖျက်မည်', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
