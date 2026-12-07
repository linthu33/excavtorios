import 'package:excaui/bloc/dsale/bloc/dsale_bloc.dart';
import 'package:excaui/models/diesel_sale_model.dart';
import 'package:excaui/ui/disal/diesel_sale_create_page.dart';
import 'package:excaui/ui/disal/diesel_sale_expandable_card.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:excaui/ui/disal/diesel_sale_edit_page.dart'; // <--- Edit Page Import ထည့်ရန်
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DieselSaleListPage extends StatefulWidget {
  const DieselSaleListPage({Key? key}) : super(key: key);

  @override
  State<DieselSaleListPage> createState() => _DieselSaleListPageState();
}

class _DieselSaleListPageState extends State<DieselSaleListPage> {
  final ScrollController _scrollController = ScrollController();
  int _currentPage = 1;
  int _totalPages = 1;
  bool _isLoadingMore = false;
  List<DieselSale> _salesList = [];

  @override
  void initState() {
    super.initState();
    _fetchSales();
    _scrollController.addListener(_onScroll);
  }

  void _fetchSales({int page = 1}) {
    context.read<DsaleBloc>().add(FetchSalesEvent(page: page, limit: 10));
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoadingMore &&
        _currentPage < _totalPages) {
      setState(() {
        _isLoadingMore = true;
      });
      _currentPage++;
      _fetchSales(page: _currentPage);
    }
  }

  Future<void> _onRefresh() async {
    _currentPage = 1;
    _salesList.clear();
    _fetchSales(page: 1);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExcaColors.pageBg,
      appBar: const ExcaHubAppBar(
        title: 'စာချုပ်စာရင်း ရောင်းချမှုများ',
        subtitle: 'ရောင်းရငွေနှင့် ကုန်ကျစရိတ်နှိုင်းယှဉ်ချက်',
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'sale_fab',
        backgroundColor: ExcaColors.yellow,
        foregroundColor: Colors.black87,
        icon: const Icon(Icons.add),
        label: const Text(
          'အသစ်',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        onPressed: () async {
          // Create Page သို့ Navigate လုပ်ခြင်း
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context
                    .read<
                      DsaleBloc
                    >(), // BLoC Instance ကို Create Page သို့ လက်ဆင့်ကမ်း ပို့ပေးခြင်း
                child: const DieselSaleCreatePage(),
              ),
            ),
          );

          // Create Page မှ စာရင်းသိမ်းပြီး ပြန်ထွက်လာပါက List ကို Auto Refresh ပြုလုပ်မည်
          _onRefresh();
        },
      ),
      body: BlocConsumer<DsaleBloc, DsaleState>(
        listener: (context, state) {
          if (state is DsaleActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
            _onRefresh();
          } else if (state is DsaleFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error), backgroundColor: Colors.red),
            );
          } else if (state is DsaleLoaded) {
            setState(() {
              _isLoadingMore = false;
              _totalPages = state.response.pagination.totalPages;
              if (state.response.pagination.currentPage == 1) {
                _salesList = List.from(state.response.data);
              } else {
                _salesList.addAll(state.response.data);
              }
            });
          }
        },
        builder: (context, state) {
          if (state is DsaleLoading && _salesList.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_salesList.isEmpty) {
            return const Center(child: Text('အရောင်းစာရင်း မရှိသေးပါ။'));
          }

          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.only(top: 10, bottom: 90),
              itemCount: _salesList.length + (_isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _salesList.length) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final item = _salesList[index];

                return DieselSaleExpandableCard(
                  sale: item,
                  onEdit: () async {
                    // Edit Page သို့ Navigate လုပ်ခြင်း
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BlocProvider.value(
                          value: context
                              .read<
                                DsaleBloc
                              >(), // BLoC Instance ကို Edit Page သို့ လက်ဆင့်ကမ်း ပို့ပေးခြင်း
                          child: DieselSaleEditPage(sale: item),
                        ),
                      ),
                    );
                    // Edit Page မှ ပြန်ထွက်လာပါက List ကို Refresh ပြုလုပ်မည်
                    _onRefresh();
                  },
                  onDelete: () {
                    _showDeleteDialog(context, item.id);
                  },
                );
              },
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
        title: const Text('စာရင်းဖျက်ရန်'),
        content: const Text('ဤအရောင်းစာရင်းကို ဖျက်ရန် သေချာပါသလား?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('မလုပ်တော့ပါ'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<DsaleBloc>().add(DeleteSaleEvent(id));
            },
            child: const Text('ဖျက်မည်', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
