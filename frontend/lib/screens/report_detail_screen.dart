import 'package:flutter/material.dart';
import '../services/report_service.dart';

class ReportDetailScreen extends StatefulWidget {
  final String endpoint;
  const ReportDetailScreen({super.key, required this.endpoint});

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  bool _isLoading = true;
  dynamic _data;
  String? _error;
  int _currentPage = 0;
  int _totalPages = 1;

  // Endpoint-urile care au paginare
  final Set<String> _pagedEndpoints = {
    'clients-with-ron',
    'transactions-above-average',
    'last-transaction-per-account',
    'internal-transactions',
  };

  bool get _isPaged => _pagedEndpoints.contains(widget.endpoint);

  @override
  void initState() {
    super.initState();
    _loadData(0);
  }

  Future<void> _loadData(int page) async {
    setState(() => _isLoading = true);
    try {
      final service = ReportService();
      dynamic result;
      switch (widget.endpoint) {
        case 'total-balance':
          result = await service.getTotalBalance();
          break;
        case 'top-clients':
          result = await service.getTopClients();
          break;
        case 'transactions-by-type':
          result = await service.getTransactionsByType();
          break;
        case 'internal-transactions':
          final paged = await service.getInternalTransactionsPaged('RO99BANKATM000000000000001', page: page);
          result = paged['content'];
          _currentPage = paged['number'];
          _totalPages = paged['totalPages'];
          break;
        case 'reconciliation':
          result = await service.getReconciliation();
          break;
        case 'new-clients':
          result = await service.getNewClientsPerMonth();
          break;
        case 'avg-balance-by-type':
          result = await service.getAverageBalanceByType();
          break;
        case 'clients-with-eur':
          result = await service.getClientsWithEurAccount();
          break;
        case 'transactions-above-average':
          final paged = await service.getTransactionsAboveAverage(page: page);
          result = paged['content'];
          _currentPage = paged['number'];
          _totalPages = paged['totalPages'];
          break;
        case 'last-transaction-per-account':
          final paged = await service.getLastTransactionPerAccount(page: page);
          result = paged['content'];
          _currentPage = paged['number'];
          _totalPages = paged['totalPages'];
          break;
        case 'clients-with-ron':
          final paged = await service.getClientsWithRonAccount(page: page);
          result = paged['content'];
          _currentPage = paged['number'];
          _totalPages = paged['totalPages'];
          break;
        case 'transfers-last-3-months':
          result = await service.getTransfersLast3Months();
          break;
        case 'transfer-volume-last-3-months':
          result = await service.getTransferVolumeLast3Months();
          break;
        case 'top-active-accounts':
          result = await service.getTopActiveAccounts();
          break;
      }
      setState(() {
        _data = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(widget.endpoint.replaceAll('-', ' ').toUpperCase()),
        backgroundColor: Colors.purple.shade700,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Eroare: $_error', style: const TextStyle(color: Colors.red)))
              : Column(
                  children: [
                    Expanded(child: _buildContent()),
                    if (_isPaged && _totalPages > 1) _buildPagination(),
                  ],
                ),
    );
  }

  Widget _buildContent() {
    if (_data is num) {
      return Center(
        child: Text(
          '${(_data as num).toStringAsFixed(2)} RON',
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.purple),
        ),
      );
    } else if (_data is List) {
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _data.length,
        itemBuilder: (context, index) {
          final item = _data[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(title: Text(item.toString())),
          );
        },
      );
    }
    return const Center(child: Text('Fără date'));
  }

  Widget _buildPagination() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ElevatedButton(
            onPressed: _currentPage > 0 ? () => _loadData(_currentPage - 1) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _currentPage > 0 ? Colors.purple.shade700 : Colors.grey,
              foregroundColor: Colors.white,
            ),
            child: const Text('Anterior'),
          ),
          Text('Pagina ${_currentPage + 1} din $_totalPages'),
          ElevatedButton(
            onPressed: _currentPage < _totalPages - 1 ? () => _loadData(_currentPage + 1) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _currentPage < _totalPages - 1 ? Colors.purple.shade700 : Colors.grey,
              foregroundColor: Colors.white,
            ),
            child: const Text('Următor'),
          ),
        ],
      ),
    );
  }
}