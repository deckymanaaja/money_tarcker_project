import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/transaksi_model.dart';

class ApiService {
  static const String baseUrl = 'http://localhost/money_tracker_api';

  Future<List<TransaksiModel>> getAllTransaksi() async {
    final response = await http.get(Uri.parse('$baseUrl/api/transaksi'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => TransaksiModel.fromMap(e)).toList();
    }
    throw Exception('Gagal mengambil data: ${response.statusCode}');
  }

  Future<int> insertTransaksi(TransaksiModel transaksi) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/transaksi'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(transaksi.toMap()),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['id'] as int;
    }
    throw Exception('Gagal menyimpan: ${response.statusCode}');
  }

  Future<void> updateTransaksi(TransaksiModel transaksi) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/transaksi/${transaksi.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(transaksi.toMap()),
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal mengupdate: ${response.statusCode}');
    }
  }

  Future<void> deleteTransaksi(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/transaksi/$id'),
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus: ${response.statusCode}');
    }
  }
}
