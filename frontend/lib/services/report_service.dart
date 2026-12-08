import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ReportService {
  static const String baseUrl = 'http://10.0.2.2:8080/api/reports';
  final _storage = const FlutterSecureStorage();

  Future<dynamic> _get(String endpoint) async {
    final token = await _storage.read(key: 'jwt_token');
    if (token == null) throw Exception('Nu ești autentificat');

    final response = await http.get(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Eroare: ${response.statusCode} - ${response.body}');
    }
  }

  Future<double> getTotalBalance() async {
    final data = await _get('total-balance');
    return (data as num).toDouble();
  }

  Future<List<dynamic>> getTopClients() async {
    return await _get('top-clients');
  }

  Future<List<dynamic>> getTransactionsByType() async {
    return await _get('transactions-by-type');
  }

  Future<List<dynamic>> getInternalTransactions(String iban) async {
    final token = await _storage.read(key: 'jwt_token');
    if (token == null) throw Exception('Nu ești autentificat');

    final response = await http.get(
      Uri.parse('$baseUrl/internal-transactions?iban=$iban'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Eroare: ${response.statusCode} - ${response.body}');
    }
  }

  Future<List<dynamic>> getReconciliation() async {
    return await _get('reconciliation');
  }

  Future<List<dynamic>> getNewClientsPerMonth() async {
    return await _get('new-clients');
  }

  Future<List<dynamic>> getAverageBalanceByType() async {
    return await _get('avg-balance-by-type');
  }

  Future<List<dynamic>> getClientsWithEurAccount() async {
    return await _get('clients-with-eur');
  }

  Future<List<dynamic>> getTransfersLast3Months() async {
    return await _get('transfers-last-3-months');
  }

  Future<List<dynamic>> getTransferVolumeLast3Months() async {
    return await _get('transfer-volume-last-3-months');
  }

  Future<List<dynamic>> getTopActiveAccounts() async {
    return await _get('top-active-accounts');
  }

  Future<Map<String, dynamic>> getClientsWithRonAccount({int page = 0, int size = 20}) async {
    return await _getPaged('clients-with-ron', page, size);
  }

  Future<Map<String, dynamic>> getTransactionsAboveAverage({int page = 0, int size = 20}) async {
    return await _getPaged('transactions-above-average', page, size);
  }

  Future<Map<String, dynamic>> getLastTransactionPerAccount({int page = 0, int size = 20}) async {
    return await _getPaged('last-transaction-per-account', page, size);
  }

  Future<Map<String, dynamic>> getInternalTransactionsPaged(String iban, {int page = 0, int size = 20}) async {
    final token = await _storage.read(key: 'jwt_token');
    if (token == null) throw Exception('Nu ești autentificat');
    final response = await http.get(
      Uri.parse('$baseUrl/internal-transactions?iban=$iban&page=$page&size=$size'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Eroare: ${response.statusCode}');
  }

  Future<Map<String, dynamic>> _getPaged(String endpoint, int page, int size) async {
    final token = await _storage.read(key: 'jwt_token');
    if (token == null) throw Exception('Nu ești autentificat');
    final response = await http.get(
      Uri.parse('$baseUrl/$endpoint?page=$page&size=$size'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Eroare: ${response.statusCode}');
  }
}