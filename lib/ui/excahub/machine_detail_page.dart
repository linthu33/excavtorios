import 'dart:convert';

import 'package:excaui/models/rental_models.dart';
import 'package:excaui/repo/rental_repositories.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// စက်အသေးစိတ် (Machine Detail) — Map Location + စက်စာရင်း
/// စက်ပိုင်ရှင် မည်မျှများစွာဖြစ်စေ — စက်ရွေး၍ Map ပေါ်တွင်
/// အလုပ်လုပ်နေသော နေရာများ (lat/lng) ကို ပြနိုင်သည်
class MachineDetailPage extends StatefulWidget {
  const MachineDetailPage({Key? key}) : super(key: key);

  @override
  State<MachineDetailPage> createState() => _MachineDetailPageState();
}

class _MachineDetailPageState extends State<MachineDetailPage> {
  late Future<List<MachineItem>> _future;
  List<MachineItem> _machines = [];
  MachineItem? _selected;
  final MapController _mapController = MapController();

  // မြန်မာနိုင်ငံ အလယ်ဗဟို (coord မရှိသော စက်များအတွက် initial)
  static const LatLng _myanmarCenter = LatLng(16.8409, 96.1735);

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<MachineItem>> _load() async {
    _machines = await context.read<MachineRepository>().fetchMachines();
    _selected =
        _machines.isNotEmpty ? _machines.first : null;
    return _machines;
  }

  LatLng get _mapCenter {
    if (_selected != null && _hasCoords(_selected!)) {
      return LatLng(
        _selected!.latitude!.toDouble(),
        _selected!.longitude!.toDouble(),
      );
    }
    // ရွေးထားသော စက်တွင် coord မရှိလျှင် — coord ရှိ စက် ပထမဆုံးကို ကြည့်မည်
    final withCoords = _machines.where(_hasCoords).toList();
    if (withCoords.isNotEmpty) {
      return LatLng(
        withCoords.first.latitude!.toDouble(),
        withCoords.first.longitude!.toDouble(),
      );
    }
    return _myanmarCenter;
  }

  bool _hasCoords(MachineItem m) =>
      m.latitude != null && m.longitude != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExcaColors.pageBg,
      appBar: const ExcaHubAppBar(
        title: 'စက်အသေးစိတ်',
        subtitle: 'စက်များ တည်နေရာ (Map) နှင့် အချက်အလက်များ',
      ),
      body: FutureBuilder<List<MachineItem>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ListView(
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.7,
                  child: Center(
                    child: Text(
                      'စက်များ ယူရာတွင် အမှားအယွင်းဖြစ်နေပါသည်။',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ),
                ),
              ],
            );
          }

          if (_machines.isEmpty) {
            return ListView(
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.7,
                  child: Center(
                    child: Text(
                      'စက် မရှိသေးပါ။\nစက်စီမံခန့်ခွဲမှုမှ စက်များ ထည့်သွင်းပါ။',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                ),
              ],
            );
          }

          // စက်ပိုင်ရှင် ၅ ခု / ၁၀ ခု / မည်မျှဖြစ်စေ —
          // အလျားလိုက် စက်ရွေး chip များဖြင့် ရွေးနိုင်သည်
          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _future = _load();
              });
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // စက်ရွေးချယ်ရန် Chips (အလျားလိုက် scroll)
                  Text(
                    'စက်ရွေးချယ်ပါ (${_machines.length} စီး)',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _machines.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final m = _machines[index];
                        final bool selected = _selected?.id == m.id;
                        return ChoiceChip(
                          label: Text(m.machineName),
                          selected: selected,
                          showCheckmark: false,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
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
                          onSelected: (_) {
                            setState(() => _selected = m);
                            if (_hasCoords(m)) {
                              _mapController.move(
                                LatLng(
                                  m.latitude!.toDouble(),
                                  m.longitude!.toDouble(),
                                ),
                                14,
                              );
                            }
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 🗺️ Map — စက်တည်နေရာများ
                  ExcaCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.map_outlined,
                                size: 16,
                                color: ExcaColors.yellowDark,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'စက်တည်နေရာများ (စက် ${_machines.where(_hasCoords).length} စီး ပြသမည်)',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(12),
                          ),
                          child: SizedBox(
                            height: 260,
                            child: FlutterMap(
                              mapController: _mapController,
                              options: MapOptions(
                                initialCenter: _mapCenter,
                                initialZoom: 13,
                              ),
                              children: [
                                TileLayer(
                                  urlTemplate:
                                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                  userAgentPackageName: 'com.excahub.app',
                                ),
                                MarkerLayer(
                                  markers: _machines
                                      .where(_hasCoords)
                                      .map(
                                        (m) => Marker(
                                          point: LatLng(
                                            m.latitude!.toDouble(),
                                            m.longitude!.toDouble(),
                                          ),
                                          width: 90,
                                          height: 50,
                                          child: GestureDetector(
                                            onTap: () =>
                                                setState(() => _selected = m),
                                            child: Column(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: _selected?.id == m.id
                                                        ? ExcaColors.yellow
                                                        : Colors.white,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                    border: Border.all(
                                                      color:
                                                          ExcaColors.yellowDark,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    m.machineName,
                                                    style: const TextStyle(
                                                      fontSize: 9,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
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
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ရွေးထားသော စက်၏ အသေးစိတ်ကတ်
                  if (_selected != null) _buildMachineDetail(_selected!),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMachineDetail(MachineItem m) {
    final (Color statusColor, String statusLabel) = switch (m.status) {
      'working' => (ExcaColors.pending, 'အလုပ်လုပ်နေ'),
      'maintenance' => (ExcaColors.expense, 'ပြုပြင်နေ'),
      _ => (ExcaColors.income, 'အသင့်ရှိ'),
    };

    return ExcaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ဓာတ်ပုံ — DB ထဲက base64 (bytes) အရင်၊ မရှိလျှင် image_url
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: double.infinity,
              height: 140,
              color: ExcaColors.yellowSoft,
              child: _buildMachinePhoto(m),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.machineName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      '${m.machineType}${m.model.isEmpty ? '' : ' • ${m.model}'}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
              ExcaStatusPill(label: statusLabel, color: statusColor),
            ],
          ),
          const SizedBox(height: 8),
          // တည်နေရာ
          _buildDetailRow(
            Icons.location_on_outlined,
            'တည်နေရာ',
            m.location.isEmpty ? '-' : m.location,
          ),
          _buildDetailRow(
            Icons.map_outlined,
            'Map (Lat/Lng)',
            _hasCoords(m)
                ? '${m.latitude}, ${m.longitude}'
                : 'ထည့်သွင်းထားခြင်း မရှိပါ',
          ),
          _buildDetailRow(
            Icons.payments_outlined,
            'ငှားရမ်းခ (ရက်)',
            '${excaMoney(m.ratePerDay)} ကျပ်',
          ),
          _buildDetailRow(
            Icons.engineering_outlined,
            'အောပရေတာ',
            m.operatorName.isEmpty ? '-' : m.operatorName,
          ),
          _buildDetailRow(
            Icons.phone_outlined,
            'ဆက်သွယ်ရန်',
            m.contactPhone.isEmpty ? '-' : m.contactPhone,
          ),
        ],
      ),
    );
  }

  /// ဓာတ်ပုံ — DB ထဲက base64 (bytes) အရင် သုံး၊ မရှိလျှင် image_url
  Widget _buildMachinePhoto(MachineItem m) {
    Widget? image;
    if (m.imageBase64.isNotEmpty) {
      try {
        image = Image.memory(
          base64Decode(m.imageBase64),
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
        );
      } catch (_) {
        image = null;
      }
    }
    image ??= m.imageUrl.isNotEmpty
        ? Image.network(
            m.imageUrl,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (_, __, ___) => const Center(
              child: Icon(Icons.precision_manufacturing, color: Colors.grey),
            ),
          )
        : null;

    return image ??
        const Center(
          child: Icon(Icons.precision_manufacturing, color: Colors.grey),
        );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          ExcaIconBox(icon: icon, size: 30),
          const SizedBox(width: 10),
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[700],
                fontWeight: FontWeight.w600,
              ),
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
