import 'package:equatable/equatable.dart';
import '../models/transaksi_model.dart';

abstract class TransaksiState extends Equatable {
  const TransaksiState();

  @override
  List<Object?> get props => [];
}

class TransaksiInitial extends TransaksiState {}

class TransaksiLoading extends TransaksiState {}

class TransaksiLoaded extends TransaksiState {
  final List<TransaksiModel> transaksiList;

  const TransaksiLoaded(this.transaksiList);

  @override
  List<Object?> get props => [transaksiList];
}

class TransaksiError extends TransaksiState {
  final String message;

  const TransaksiError(this.message);

  @override
  List<Object?> get props => [message];
}
