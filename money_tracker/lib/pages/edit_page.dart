import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../cubit/transaksi_cubit.dart';
import '../models/transaksi_model.dart';

class EditPage extends StatefulWidget {
  final TransaksiModel transaksi;
  const EditPage({super.key, required this.transaksi});

  @override
  State<EditPage> createState() => _EditPageState();
}

class _EditPageState extends State<EditPage> {
  late final TextEditingController _judulController;
  late final TextEditingController _jumlahController;
  late String _kategori;
  late String _tipe;
  late DateTime _tanggal;

  final List<String> _kategoriList = ['Makanan', 'Transport', 'Belanja', 'Tagihan', 'Hiburan', 'Gaji', 'Lainnya'];

  @override
  void initState() {
    super.initState();
    _judulController = TextEditingController(text: widget.transaksi.judul);
    _jumlahController = TextEditingController(text: widget.transaksi.jumlah.toString());
    _kategori = widget.transaksi.kategori;
    _tipe = widget.transaksi.tipe;
    _tanggal = widget.transaksi.tanggal;
  }

  @override
  void dispose() {
    _judulController.dispose();
    _jumlahController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _tanggal = picked);
    }
  }

  void _simpan() {
    final transaksi = widget.transaksi.copyWith(
      judul: _judulController.text,
      kategori: _kategori,
      jumlah: double.parse(_jumlahController.text),
      tipe: _tipe,
      tanggal: _tanggal,
    );

    context.read<TransaksiCubit>().updateTransaksi(transaksi);
    Navigator.pop(context);
  }

  void _hapus() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Transaksi'),
        content: const Text('Yakin ingin menghapus transaksi ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton.tonalIcon(
            onPressed: () {
              context.read<TransaksiCubit>().deleteTransaksi(widget.transaksi.id!);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            icon: const Icon(Icons.delete, color: Colors.red),
            label: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Transaksi'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.delete, color: Colors.red, size: 20),
            ),
            onPressed: _hapus,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Jenis Transaksi', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'pemasukan', label: Text('Pemasukan'), icon: Icon(Icons.arrow_downward)),
                ButtonSegment(value: 'pengeluaran', label: Text('Pengeluaran'), icon: Icon(Icons.arrow_upward)),
              ],
              selected: {_tipe},
              onSelectionChanged: (v) => setState(() => _tipe = v.first),
              style: ButtonStyle(
                shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              ),
            ),
            const SizedBox(height: 24),
            Text('Judul', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            TextFormField(
              controller: _judulController,
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerLow,
              ),
            ),
            const SizedBox(height: 20),
            Text('Jumlah', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            TextFormField(
              controller: _jumlahController,
              decoration: InputDecoration(
                prefixText: 'Rp ',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerLow,
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            Text('Kategori', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _kategori,
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerLow,
              ),
              items: _kategoriList.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
              onChanged: (v) => setState(() => _kategori = v!),
            ),
            const SizedBox(height: 20),
            Text('Tanggal', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pilihTanggal,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: theme.colorScheme.surfaceContainerLow,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(DateFormat('dd MMMM yyyy', 'id').format(_tanggal),
                        style: const TextStyle(fontSize: 16)),
                    const Icon(Icons.calendar_month),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: _simpan,
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Simpan Perubahan', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
