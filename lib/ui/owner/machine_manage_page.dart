import 'dart:convert';
import 'dart:typed_data';

import 'package:excaui/models/rental_models.dart';
import 'package:excaui/repo/rental_repositories.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

/// စက်စီမံခန့်ခွဲမှု — စက်ပိုင်ရှင် (Owner)
/// POST/PUT/DELETE /api/machines — စက်အသစ်ထည့်ခြင်း / ပြင်ဆင်ခြင်း / ဖျက်သိမ်းခြင်း
class MachineManagePage extends StatefulWidget {
  const MachineManagePage({Key? key}) : super(key: key);

  @override
  State<MachineManagePage> createState() => _MachineManagePageState();
}

class _MachineManagePageState extends State<MachineManagePage> {
  late Future<List<MachineItem>> _future;
  List<MachineItem> _machines = [];

  @override
  void initState() {
    super.initState();
    _future = _loadMachines();
  }

  Future<List<MachineItem>> _loadMachines() async {
    _machines = await context.read<MachineRepository>().fetchMachines();
    return _machines;
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _loadMachines();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExcaColors.pageBg,
      appBar: const ExcaHubAppBar(
        title: 'စက်စီမံခန့်ခွဲမှု',
        subtitle: 'စက်များ ထည့်သွင်းခြင်း / ပြင်ဆင်ခြင်း / ဖျက်သိမ်းခြင်း',
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'machine_add_fab',
        backgroundColor: ExcaColors.yellow,
        foregroundColor: Colors.black87,
        icon: const Icon(Icons.add),
        label: const Text(
          'စက်အသစ်',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        onPressed: () => _showFormSheet(),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<MachineItem>>(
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
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 40,
                            color: Colors.red[300],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'စက်များ ယူရာတွင် အမှားအယွင်းဖြစ်နေပါသည်။',
                            style: TextStyle(color: Colors.grey[700]),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'အောက်သို့ဆွဲ၍ ပြန်ကြိုးစားပါ။',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }

            final machines = _machines;
            if (machines.isEmpty) {
              return ListView(
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.precision_manufacturing,
                            size: 44,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'စက် မရှိသေးပါ။\n"စက်အသစ်" ခလုတ်ဖြင့် စတင်ထည့်ပါ။',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.only(top: 10, bottom: 90),
              itemCount: machines.length,
              itemBuilder: (context, index) =>
                  _buildMachineCard(machines[index]),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMachineCard(MachineItem machine) {
    final (Color statusColor, String statusLabel) = switch (machine.status) {
      'working' => (ExcaColors.pending, 'အလုပ်လုပ်နေ'),
      'maintenance' => (ExcaColors.expense, 'ပြုပြင်နေ'),
      _ => (ExcaColors.income, 'အသင့်ရှိ'),
    };

    return ExcaCard(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMachineImage(machine, size: 70),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        machine.machineName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ExcaStatusPill(label: statusLabel, color: statusColor),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${machine.machineType}${machine.model.isEmpty ? '' : ' • ${machine.model}'}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                ),
                const SizedBox(height: 4),
                _buildInfoLine(
                  Icons.payments_outlined,
                  '${excaMoney(machine.ratePerDay)} ကျပ်/ရက်',
                  valueColor: ExcaColors.income,
                ),
                _buildInfoLine(
                  Icons.location_on_outlined,
                  machine.location.isEmpty ? '-' : machine.location,
                ),
                _buildInfoLine(
                  Icons.engineering_outlined,
                  machine.operatorName.isEmpty
                      ? 'အောပရေတာ: -'
                      : 'အောပရေတာ: ${machine.operatorName}',
                ),
                _buildInfoLine(
                  Icons.phone_outlined,
                  machine.contactPhone.isEmpty
                      ? 'ဆက်သွယ်ရန်: -'
                      : 'ဆက်သွယ်ရန်: ${machine.contactPhone}',
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildActionBtn(
                        icon: Icons.edit_outlined,
                        label: 'ပြင်မည်',
                        color: ExcaColors.profit,
                        onTap: () => _showFormSheet(machine: machine),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildActionBtn(
                        icon: Icons.delete_outline,
                        label: 'ဖျက်မည်',
                        color: ExcaColors.expense,
                        onTap: () => _confirmDelete(machine),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ဓာတ်ပုံပြသမည် — DB ထဲက base64 (bytes) အရင်၊ မရှိလျှင် image_url
  Widget _buildMachineImage(MachineItem machine, {double size = 70}) {
    Widget? image;
    if (machine.imageBase64.isNotEmpty) {
      try {
        image = Image.memory(
          base64Decode(machine.imageBase64),
          fit: BoxFit.cover,
        );
      } catch (_) {
        image = null;
      }
    }
    image ??= machine.imageUrl.isNotEmpty
        ? Image.network(
            machine.imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Center(
              child: Icon(Icons.precision_manufacturing, color: Colors.grey),
            ),
          )
        : null;

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: size,
        height: size,
        color: ExcaColors.yellowSoft,
        child: image ??
            const Center(
              child: Icon(Icons.precision_manufacturing, color: Colors.grey),
            ),
      ),
    );
  }

  Widget _buildInfoLine(
    IconData icon,
    String text, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        children: [
          Icon(icon, size: 13, color: Colors.black54),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 11,
                color: valueColor ?? Colors.grey[700],
                fontWeight: valueColor != null ? FontWeight.w800 : null,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= ဖောင် (အသစ်ထည့်/ပြင်ဆင်) =================

  void _showFormSheet({MachineItem? machine}) {
    final bool isEdit = machine != null;
    final TextEditingController nameCtrl =
        TextEditingController(text: machine?.machineName ?? '');
    final TextEditingController typeCtrl =
        TextEditingController(text: machine?.machineType ?? '');
    final TextEditingController modelCtrl =
        TextEditingController(text: machine?.model ?? '');
    final TextEditingController rateCtrl = TextEditingController(
      text: machine == null || machine.ratePerDay == 0
          ? ''
          : machine.ratePerDay.toString(),
    );
    final TextEditingController locationCtrl =
        TextEditingController(text: machine?.location ?? '');
    final TextEditingController imageCtrl =
        TextEditingController(text: machine?.imageUrl ?? '');
    final TextEditingController operatorCtrl =
        TextEditingController(text: machine?.operatorName ?? '');
    final TextEditingController phoneCtrl =
        TextEditingController(text: machine?.contactPhone ?? '');
    final TextEditingController latCtrl = TextEditingController(
      text: machine?.latitude == null ? '' : machine!.latitude.toString(),
    );
    final TextEditingController lngCtrl = TextEditingController(
      text: machine?.longitude == null ? '' : machine!.longitude.toString(),
    );
    String status = machine?.status ?? 'ready';
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    Uint8List? pickedBytes;
    String pickedBase64 = '';
    String pickedFileName = '';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEdit
                            ? 'စက်အချက်အလက် ပြင်ဆင်မည်'
                            : 'စက်အသစ် ထည့်သွင်းမည်',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _buildField(
                        controller: nameCtrl,
                        label: 'စက်အမည် *',
                        hint: 'ဥပမာ - Komatsu Excavator 1',
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'ဖြည့်စွက်ပါ' : null,
                      ),
                      _buildField(
                        controller: typeCtrl,
                        label: 'စက်အမျိုးအစား *',
                        hint: 'ဥပမာ - Excavator / Loader / Bulldozer',
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'ဖြည့်စွက်ပါ' : null,
                      ),
                      _buildField(
                        controller: modelCtrl,
                        label: 'Model',
                        hint: 'ဥပမာ - PC200-8',
                      ),
                      _buildField(
                        controller: rateCtrl,
                        label: '၁ ရက် ငှားရမ်းခ (ကျပ်)',
                        hint: 'ဥပမာ - 50000',
                        keyboardType: TextInputType.number,
                      ),
                      _buildField(
                        controller: locationCtrl,
                        label: 'စက်တည်နေရာ',
                        hint: 'ဥပမာ - ရန်ကုန်',
                      ),
                      _buildField(
                        controller: imageCtrl,
                        label: 'ဓာတ်ပုံ URL (Optional)',
                        hint: 'https://...',
                      ),
                      // 📷 ဓာတ်ပုံ ရွေး၍ DB ထဲ bytes (base64) အနေနှင့် သိမ်းမည်
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: ExcaColors.pageBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: ExcaColors.border),
                        ),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () async {
                                try {
                                  final picker = ImagePicker();
                                  final picked = await picker.pickImage(
                                    source: ImageSource.gallery,
                                    maxWidth: 800,
                                    imageQuality: 60,
                                  );
                                  if (picked == null) {
                                    debugPrint(
                                      '[ExcaHub] ImagePicker → null (ရွေးမလုပ်ခဲ့ပါ / platform မထောက်ပံ့ပါ)',
                                    );
                                    return;
                                  }
                                  // 🌐 Web-compatible — XFile.readAsBytes()
                                  // (dart:io File က Web မှ မအလုပ်လုပ်ပါ)
                                  final bytes = await picked.readAsBytes();
                                  debugPrint(
                                    '[ExcaHub] Image picked — name: ${picked.name}, bytes: ${bytes.length}, base64 length: ${base64Encode(bytes).length}',
                                  );
                                  setSheetState(() {
                                    pickedBytes = bytes;
                                    pickedBase64 = base64Encode(bytes);
                                    pickedFileName = picked.name;
                                  });
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'ဓာတ်ပုံ ရွေးပြီး — ${picked.name} '
                                        '(${(bytes.length / 1024).toStringAsFixed(0)} KB)',
                                      ),
                                      backgroundColor: ExcaColors.income,
                                    ),
                                  );
                                } catch (e) {
                                  debugPrint(
                                    '[ExcaHub] Image pick error: $e',
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'ဓာတ်ပုံ ရွေးရာတွင် အမှားဖြစ်ပါသည်: $e',
                                      ),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  width: 60,
                                  height: 60,
                                  color: ExcaColors.yellowSoft,
                                  child: pickedBytes != null
                                      ? Image.memory(
                                          pickedBytes!,
                                          fit: BoxFit.cover,
                                        )
                                      : const Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.add_a_photo_outlined,
                                              size: 20,
                                              color: Colors.grey,
                                            ),
                                            Text(
                                              'ဓာတ်ပုံ',
                                              style: TextStyle(
                                                fontSize: 9,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    pickedBase64.isNotEmpty
                                        ? 'ဓာတ်ပုံ ရွေးပြီးပါပြီ (DB ထဲ bytes အနေနှင့် သိမ်းမည်)'
                                        : 'ဓာတ်ပုံ ရွေးမည် — ဂါလာရီမှ ရွေးပါ\n(DB ထဲ bytes အနေနှင့် တိုက်ရိုက် သိမ်းမည်)',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: pickedBase64.isNotEmpty
                                          ? ExcaColors.income
                                          : Colors.grey[600],
                                      fontWeight: pickedBase64.isNotEmpty
                                          ? FontWeight.w700
                                          : null,
                                    ),
                                  ),
                                  // 📁 ရွေးထားသော ဓာတ်ပုံ၏ filename + size
                                  if (pickedFileName.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      '📁 $pickedFileName '
                                      '(${(pickedBytes!.length / 1024).toStringAsFixed(0)} KB)',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.black87,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildField(
                        controller: operatorCtrl,
                        label: 'အောပရေတာအမည်',
                        hint: 'ဥပမာ - ကိုဇော်',
                      ),
                      _buildField(
                        controller: phoneCtrl,
                        label: 'ဆက်သွယ်ဖုန်းနံပါတ်',
                        hint: 'ဥပမာ - 09xxxxxxxxx',
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '📍 Map Location (စက်အလုပ်လုပ်နေသော နေရာ)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        'Map ဖွင့်၍ နေရာရွေးပြီး lat/long ကို ပြန်ကူးထည့်ပါ',
                        style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: _buildField(
                              controller: latCtrl,
                              label: 'Latitude',
                              hint: 'ဥပမာ - 16.8409',
                              keyboardType: const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildField(
                              controller: lngCtrl,
                              label: 'Longitude',
                              hint: 'ဥပမာ - 96.1735',
                              keyboardType: const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // 🌍 Google Maps / Bing Maps ဖွင့်မည့် ခလုတ်
                          Material(
                            color: ExcaColors.yellow,
                            borderRadius: BorderRadius.circular(10),
                            child: InkWell(
                              onTap: () =>
                                  _openMapChooser(ctx, latCtrl, lngCtrl),
                              borderRadius: BorderRadius.circular(10),
                              child: const Padding(
                                padding: EdgeInsets.all(10),
                                child: Icon(
                                  Icons.public,
                                  size: 22,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'အခြေအနေ (Status)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: ExcaColors.pageBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: ExcaColors.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: status,
                            isExpanded: true,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.black87,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'ready',
                                child: Text('အသင့်ရှိ (Ready)'),
                              ),
                              DropdownMenuItem(
                                value: 'working',
                                child: Text('အလုပ်လုပ်နေ (Working)'),
                              ),
                              DropdownMenuItem(
                                value: 'maintenance',
                                child: Text('ပြုပြင်နေ (Maintenance)'),
                              ),
                            ],
                            onChanged: (v) =>
                                setSheetState(() => status = v ?? 'ready'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      ExcaYellowButton(
                        icon: isEdit ? Icons.check : Icons.add,
                        label: isEdit ? 'ပြင်ဆင်မည်' : 'ထည့်သွင်းမည်',
                        onTap: () async {
                          if (!formKey.currentState!.validate()) return;

                          final navigator = Navigator.of(ctx);
                          final messenger = ScaffoldMessenger.of(context);
                          final body = <String, dynamic>{
                            'machine_name': nameCtrl.text.trim(),
                            'machine_type': typeCtrl.text.trim(),
                            'model': modelCtrl.text.trim(),
                            'rate_per_day':
                                num.tryParse(rateCtrl.text.trim()) ?? 0,
                            'location': locationCtrl.text.trim(),
                            'image_url': imageCtrl.text.trim(),
                            'image_base64': pickedBase64.isNotEmpty
                                ? pickedBase64
                                : (machine?.imageBase64 ?? ''),
                            'operator_name': operatorCtrl.text.trim(),
                            'contact_phone': phoneCtrl.text.trim(),
                            'latitude':
                                num.tryParse(latCtrl.text.trim()) ?? null,
                            'longitude':
                                num.tryParse(lngCtrl.text.trim()) ?? null,
                            'status': status,
                          };

                          // 🔍 Debug — image_base64 တကယ် ပါလာမလာ စစ်ရန်
                          debugPrint(
                            '[ExcaHub] Machine save — image_base64 length: '
                            '${(body['image_base64'] as String?)?.length ?? 0}, '
                            'body length: ${json.encode(body).length}',
                          );

                          try {
                            final repo = context.read<MachineRepository>();
                            if (isEdit) {
                              await repo.updateMachine(machine.id, body);
                            } else {
                              await repo.createMachine(body);
                            }
                            if (!mounted) return;
                            navigator.pop();
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  isEdit
                                      ? 'စက်အချက်အလက် ပြင်ဆင်ပြီးပါပြီ။'
                                      : 'စက်အသစ် ထည့်သွင်းပြီးပါပြီ။',
                                ),
                                backgroundColor: ExcaColors.income,
                              ),
                            );
                            _refresh();
                          } catch (e) {
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  'သိမ်းဆည်းရာတွင် အမှားအယွင်းရှိပါသည် — $e',
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('မလုပ်တော့ပါ'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// 🌍 Google Maps / Bing Maps — အခမဲ့ external app ဖြင့် ဖွင့်မည်
  /// (In-app map / auto location မသုံးပါ — API cost မဖြစ်စေရန်)
  /// Map တွင် နေရာရွေးပြီး lat/long ကို ကူး၍ ဖောင်ထဲ ပြန်ထည့်ရမည်
  Future<void> _openMapChooser(
    BuildContext ctx,
    TextEditingController latCtrl,
    TextEditingController lngCtrl,
  ) async {
    final String lat = latCtrl.text.trim();
    final String lng = lngCtrl.text.trim();
    final bool hasCoords = lat.isNotEmpty && lng.isNotEmpty;

    await showModalBottomSheet<void>(
      context: ctx,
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
                  '🗺️ Map ဖွင့်မည်',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  '၁။ Map တွင် စက်အလုပ်လုပ်နေသော နေရာကို ရှာပါ\n'
                  '၂။ နေရာကို နှိပ်၍ lat/long ကို copy လုပ်ပါ\n'
                  '၃။ ဖောင်ထဲမှာ Latitude / Longitude ပြန်ထည့်ပါ',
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
                        onTap: () async {
                          Navigator.pop(sheetCtx);
                          final Uri uri = Uri.parse(
                            hasCoords
                                ? 'https://www.google.com/maps/@?api=1&map_action=map&center=$lat,$lng'
                                : 'https://www.google.com/maps',
                          );
                          try {
                            final bool ok = await launchUrl(
                              uri,
                              mode: LaunchMode.externalApplication,
                            );
                            if (!ok && mounted) _showMapLaunchError();
                          } catch (_) {
                            if (mounted) _showMapLaunchError();
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _mapOptionButton(
                        icon: Icons.public,
                        label: 'Bing Maps',
                        color: const Color(0xFF008373),
                        onTap: () async {
                          Navigator.pop(sheetCtx);
                          final Uri uri = Uri.parse(
                            hasCoords
                                ? 'https://www.bing.com/maps?q=$lat,$lng'
                                : 'https://www.bing.com/maps',
                          );
                          try {
                            final bool ok = await launchUrl(
                              uri,
                              mode: LaunchMode.externalApplication,
                            );
                            if (!ok && mounted) _showMapLaunchError();
                          } catch (_) {
                            if (mounted) _showMapLaunchError();
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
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

  void _showMapLaunchError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Map ဖွင့်ရန် မအောင်မြင်ပါ — Google Maps / Bing Maps app သို့ browser တပ်ဆင်ထားပါ။',
        ),
        backgroundColor: ExcaColors.pending,
      ),
    );
  }

  Widget _mapOptionButton({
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

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          hintStyle: TextStyle(fontSize: 12, color: Colors.grey[400]),
          labelStyle: const TextStyle(fontSize: 12),
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          filled: true,
          fillColor: ExcaColors.pageBg,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: ExcaColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: ExcaColors.border),
          ),
        ),
      ),
    );
  }

  // ================= ဖျက်သိမ်းခြင်း =================

  void _confirmDelete(MachineItem machine) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('စက်ဖျက်သိမ်းရန်'),
        content: Text(
          '"${machine.machineName}" ကို ဖျက်သိမ်းရန် သေချာပါသလား?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('မလုပ်တော့ပါ'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await context.read<MachineRepository>().deleteMachine(machine.id);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('စက်ဖျက်သိမ်းပြီးပါပြီ။'),
                    backgroundColor: ExcaColors.income,
                  ),
                );
                _refresh();
              } catch (_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('ဖျက်သိမ်းရာတွင် အမှားအယွင်းရှိပါသည်။'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text(
              'ဖျက်သိမ်းမည်',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
