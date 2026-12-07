import 'package:excaui/ui/dbalance/diesel_balance_create_page.dart';
import 'package:excaui/ui/dbalance/diesel_balance_edit_page.dart';
import 'package:excaui/ui/dbalance/diesel_balance_expandable_card.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:excaui/bloc/dbalance/bloc/dbalance_bloc.dart';
import 'package:excaui/models/diesel_balance_model.dart';

class DieselBalanceListPage extends StatefulWidget {
  const DieselBalanceListPage({Key? key}) : super(key: key);

  @override
  State<DieselBalanceListPage> createState() => _DieselBalanceListPageState();
}

class _DieselBalanceListPageState extends State<DieselBalanceListPage> {
  final ScrollController _scrollController = ScrollController();
  int _currentPage = 1;
  int _totalPages = 1;
  bool _isLoadingMore = false;
  List<DieselBalance> _balancesList = [];

  @override
  void initState() {
    super.initState();
    _fetchBalances();
    _scrollController.addListener(_onScroll);
  }

  void _fetchBalances({int page = 1}) {
    context.read<DbalanceBloc>().add(FetchBalancesEvent(page: page, limit: 10));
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
      _fetchBalances(page: _currentPage);
    }
  }

  Future<void> _onRefresh() async {
    _currentPage = 1;
    _balancesList.clear();
    _fetchBalances(page: 1);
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
        title: 'ငွေစာရင်းအင်္ဂါရပ်စိစစ်ခြင်း (Settlement)',
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'balance_fab',
        backgroundColor: ExcaColors.yellow,
        foregroundColor: Colors.black87,
        icon: const Icon(Icons.add),
        label: const Text(
          'စာရင်းအသစ်',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<DbalanceBloc>(),
                child: const DieselBalanceCreatePage(),
              ),
            ),
          );
          _onRefresh();
        },
      ),
      body: BlocConsumer<DbalanceBloc, DbalanceState>(
        listener: (context, state) {
          if (state is DbalanceActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
            _onRefresh();
          } else if (state is DbalanceFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error), backgroundColor: Colors.red),
            );
          } else if (state is DbalanceLoaded) {
            setState(() {
              _isLoadingMore = false;
              _totalPages = state.response.pagination.totalPages;
              if (state.response.pagination.currentPage == 1) {
                _balancesList = List.from(state.response.data);
              } else {
                _balancesList.addAll(state.response.data);
              }
            });
          }
        },
        builder: (context, state) {
          if (state is DbalanceLoading && _balancesList.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_balancesList.isEmpty) {
            return const Center(child: Text('လက်ကျန်စာရင်း မရှိသေးပါ။'));
          }

          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: ListView.builder(
              shrinkWrap: true, // 💡 Height ကို ကန့်သတ်ပေးသည်
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 10, bottom: 90),
              controller: _scrollController,
              itemCount: _balancesList.length + (_isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _balancesList.length) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final item = _balancesList[index];

                return DieselBalanceExpandableCard(
                  balance: item,
                  onEdit: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BlocProvider.value(
                          value: context.read<DbalanceBloc>(),
                          child: DieselBalanceEditPage(balance: item),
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
        content: const Text('ဤလက်ကျန်စာရင်းကို ဖျက်ရန် သေချာပါသလား?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('မလုပ်တော့ပါ'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<DbalanceBloc>().add(DeleteBalanceEvent(id));
            },
            child: const Text('ဖျက်မည်', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
