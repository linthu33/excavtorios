import 'package:excaui/bloc/purchase/bloc/dpurchase_bloc.dart';
import 'package:excaui/ui/purchase/diesel_purchase_create_page.dart';
import 'package:excaui/ui/purchase/diesel_purchase_edit_page.dart';
import 'package:excaui/ui/purchase/diesel_purchase_expandable_card.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:excaui/models/diesel_purchase_model.dart';

class DieselPurchaseListPage extends StatefulWidget {
  const DieselPurchaseListPage({Key? key}) : super(key: key);

  @override
  State<DieselPurchaseListPage> createState() => _DieselPurchaseListPageState();
}

class _DieselPurchaseListPageState extends State<DieselPurchaseListPage> {
  final ScrollController _scrollController = ScrollController();
  int _currentPage = 1;
  int _totalPages = 1;
  bool _isLoadingMore = false;
  List<DieselPurchase> _purchasesList = [];

  @override
  void initState() {
    super.initState();
    _fetchPurchases();
    _scrollController.addListener(_onScroll);
  }

  void _fetchPurchases({int page = 1}) {
    context.read<DpurchaseBloc>().add(
      FetchPurchasesEvent(page: page, limit: 10),
    );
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
      _fetchPurchases(page: _currentPage);
    }
  }

  Future<void> _onRefresh() async {
    _currentPage = 1;
    _purchasesList.clear();
    _fetchPurchases(page: 1);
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
      appBar: const ExcaHubAppBar(title: 'ကုန်ကျစရိတ်အမျိုးအစားများ'),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'purchase_fab',
        backgroundColor: ExcaColors.yellow,
        foregroundColor: Colors.black87,
        icon: const Icon(Icons.add),
        label: const Text(
          'ကုန်ကျစရိတ် အသစ်',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<DpurchaseBloc>(),
                child: const DieselPurchaseCreatePage(),
              ),
            ),
          );
          _onRefresh();
        },
      ),
      body: BlocConsumer<DpurchaseBloc, DpurchaseState>(
        listener: (context, state) {
          if (state is DpurchaseActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
            _onRefresh();
          } else if (state is DpurchaseFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error), backgroundColor: Colors.red),
            );
          } else if (state is DpurchaseLoaded) {
            setState(() {
              _isLoadingMore = false;
              _totalPages = state.response.pagination.totalPages;
              if (state.response.pagination.currentPage == 1) {
                _purchasesList = List.from(state.response.data);
              } else {
                _purchasesList.addAll(state.response.data);
              }
            });
          }
        },
        builder: (context, state) {
          if (state is DpurchaseLoading && _purchasesList.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_purchasesList.isEmpty) {
            return const Center(child: Text('အဝယ်စာရင်း မရှိသေးပါ။'));
          }

          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.only(top: 10, bottom: 90),
              itemCount: _purchasesList.length + (_isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _purchasesList.length) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final item = _purchasesList[index];

                return DieselPurchaseExpandableCard(
                  purchase: item,
                  onEdit: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BlocProvider.value(
                          value: context.read<DpurchaseBloc>(),
                          child: DieselPurchaseEditPage(purchase: item),
                        ),
                      ),
                    );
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
        content: const Text('ဤအဝယ်စာရင်းကို ဖျက်ရန် သေချာပါသလား?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('မလုပ်တော့ပါ'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<DpurchaseBloc>().add(DeletePurchaseEvent(id));
            },
            child: const Text('ဖျက်မည်', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
