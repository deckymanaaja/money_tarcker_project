import 'package:flutter_bloc/flutter_bloc.dart';
import 'transaksi_state.dart';
import '../models/transaksi_model.dart';
import '../services/api_service.dart';

class TransaksiCubit extends Cubit<TransaksiState> {
  final ApiService _api = ApiService();

  TransaksiCubit() : super(TransaksiInitial());

  Future<void> loadTransaksi() async {
    emit(TransaksiLoading());
    try {
      final list = await _api.getAllTransaksi();
      emit(TransaksiLoaded(list));
    } catch (e) {
      emit(TransaksiError(e.toString()));
    }
  }

  Future<void> addTransaksi(TransaksiModel transaksi) async {
    await _api.insertTransaksi(transaksi);
    await loadTransaksi();
  }

  Future<void> updateTransaksi(TransaksiModel transaksi) async {
    await _api.updateTransaksi(transaksi);
    await loadTransaksi();
  }

  Future<void> deleteTransaksi(int id) async {
    await _api.deleteTransaksi(id);
    await loadTransaksi();
  }
}
