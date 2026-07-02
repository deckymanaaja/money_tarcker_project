import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../cubit/transaksi_cubit.dart';
import '../cubit/transaksi_state.dart';
import '../models/transaksi_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<TransaksiCubit>().loadTransaksi();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: BlocBuilder<TransaksiCubit, TransaksiState>(
        builder: (context, state) {
          if (state is TransaksiLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is TransaksiError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          if (state is TransaksiLoaded) {
            return _DashboardContent(transaksiList: state.transaksiList, theme: theme);
          }
          return const SizedBox();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/tambah'),
        icon: const Icon(Icons.add),
        label: const Text('Transaksi Baru'),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  final List<TransaksiModel> transaksiList;
  final ThemeData theme;

  const _DashboardContent({required this.transaksiList, required this.theme});

  @override
  Widget build(BuildContext context) {
    final totalPemasukan = transaksiList
        .where((t) => t.tipe == 'pemasukan')
        .fold(0.0, (sum, t) => sum + t.jumlah);
    final totalPengeluaran = transaksiList
        .where((t) => t.tipe == 'pengeluaran')
        .fold(0.0, (sum, t) => sum + t.jumlah);
    final saldo = totalPemasukan - totalPengeluaran;

    final kategoriMap = <String, double>{};
    for (final t in transaksiList.where((t) => t.tipe == 'pengeluaran')) {
      kategoriMap[t.kategori] = (kategoriMap[t.kategori] ?? 0) + t.jumlah;
    }
    final totalPeng = kategoriMap.values.fold(0.0, (a, b) => a + b);

    final bulanIni = transaksiList.where((t) =>
        t.tanggal.month == DateTime.now().month &&
        t.tanggal.year == DateTime.now().year);
    final pengBulanIni = bulanIni
        .where((t) => t.tipe == 'pengeluaran')
        .fold(0.0, (sum, t) => sum + t.jumlah);
    final pemaBulanIni = bulanIni
        .where((t) => t.tipe == 'pemasukan')
        .fold(0.0, (sum, t) => sum + t.jumlah);

    final now = DateTime.now();
    final greeting = _getGreeting(now.hour);
    final dateStr = DateFormat('EEEE, dd MMMM yyyy', 'id').format(now);

    return RefreshIndicator(
      onRefresh: () => context.read<TransaksiCubit>().loadTransaksi(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          _HeaderSliver(
            greeting: greeting,
            dateStr: dateStr,
            saldo: saldo,
            totalPemasukan: totalPemasukan,
            totalPengeluaran: totalPengeluaran,
          ),
          if (transaksiList.isEmpty)
            SliverFillRemaining(child: _EmptyState())
          else ...[
            if (totalPeng > 0)
              SliverToBoxAdapter(
                child: _KategoriSection(
                  kategoriMap: kategoriMap,
                  totalPeng: totalPeng,
                  theme: theme,
                ),
              ),
            if (bulanIni.isNotEmpty)
              SliverToBoxAdapter(
                child: _BulanIniCard(
                  pemasukan: pemaBulanIni,
                  pengeluaran: pengBulanIni,
                  theme: theme,
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    Icon(Icons.history, size: 20, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Text('Riwayat Transaksi',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final t = transaksiList[index];
                  return _TransaksiItem(t: t, theme: theme);
                },
                childCount: transaksiList.length,
              ),
            ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
          ],
        ],
      ),
    );
  }

  String _getGreeting(int hour) {
    if (hour < 12) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }
}

class _HeaderSliver extends StatelessWidget {
  final String greeting;
  final String dateStr;
  final double saldo;
  final double totalPemasukan;
  final double totalPengeluaran;

  const _HeaderSliver({
    required this.greeting,
    required this.dateStr,
    required this.saldo,
    required this.totalPemasukan,
    required this.totalPengeluaran,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: false,
      stretch: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF1A1A2E),
                Color(0xFF16213E),
                Color(0xFF0F3460),
              ],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(greeting,
                              style: const TextStyle(color: Colors.white70, fontSize: 14)),
                          const SizedBox(height: 2),
                          Text(dateStr,
                              style: const TextStyle(color: Colors.white54, fontSize: 12)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.account_balance_wallet_rounded,
                            color: Colors.white, size: 28),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text('Saldo Anda',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(
                    NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(saldo),
                    style: const TextStyle(
                        color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _MiniStatCard(
                        icon: Icons.arrow_downward,
                        label: 'Pemasukan',
                        amount: totalPemasukan,
                        color: const Color(0xFF4CAF50),
                      ),
                      const SizedBox(width: 12),
                      _MiniStatCard(
                        icon: Icons.arrow_upward,
                        label: 'Pengeluaran',
                        amount: totalPengeluaran,
                        color: const Color(0xFFEF5350),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final double amount;
  final Color color;

  const _MiniStatCard({
    required this.icon,
    required this.label,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(color: Colors.white60, fontSize: 11)),
                  Text(
                    NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0)
                        .format(amount),
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KategoriSection extends StatelessWidget {
  final Map<String, double> kategoriMap;
  final double totalPeng;
  final ThemeData theme;

  const _KategoriSection({
    required this.kategoriMap,
    required this.totalPeng,
    required this.theme,
  });

  static const _warnaKategori = {
    'Makanan': Color(0xFFFF7043),
    'Transport': Color(0xFF42A5F5),
    'Belanja': Color(0xFFEC407A),
    'Tagihan': Color(0xFFAB47BC),
    'Hiburan': Color(0xFFFFCA28),
    'Gaji': Color(0xFF66BB6A),
    'Lainnya': Color(0xFF78909C),
  };

  @override
  Widget build(BuildContext context) {
    final sorted = kategoriMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top3 = sorted.take(3).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        color: theme.colorScheme.surfaceContainerLow,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.pie_chart_rounded, size: 20, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Text('Pengeluaran per Kategori',
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 16),
              ...top3.map((e) {
                final warna = _warnaKategori[e.key] ?? const Color(0xFF78909C);
                final persen = totalPeng > 0 ? e.value / totalPeng : 0.0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 10, height: 10,
                                decoration: BoxDecoration(
                                    color: warna, shape: BoxShape.circle),
                              ),
                              const SizedBox(width: 8),
                              Text(e.key, style: const TextStyle(fontSize: 13)),
                            ],
                          ),
                          Text(
                            NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0)
                                .format(e.value),
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: persen,
                          backgroundColor: warna.withValues(alpha: 0.15),
                          valueColor: AlwaysStoppedAnimation(warna),
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              if (sorted.length > 3)
                Text('+${sorted.length - 3} kategori lainnya',
                    style: TextStyle(color: Colors.grey[500], fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

class _BulanIniCard extends StatelessWidget {
  final double pemasukan;
  final double pengeluaran;
  final ThemeData theme;

  const _BulanIniCard({
    required this.pemasukan,
    required this.pengeluaran,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = (pemasukan + pengeluaran) > 0
        ? pengeluaran / (pemasukan + pengeluaran)
        : 0.5;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.4),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              SizedBox(
                width: 64, height: 64,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 64, height: 64,
                      child: CircularProgressIndicator(
                        value: ratio,
                        strokeWidth: 7,
                        backgroundColor: Colors.green.withValues(alpha: 0.15),
                        valueColor: const AlwaysStoppedAnimation(Colors.red),
                      ),
                    ),
                    Text('${(ratio * 100).toInt()}%',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ringkasan Bulan Ini',
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    _RowMini(icon: Icons.arrow_downward, label: 'Pemasukan',
                        amount: pemasukan, color: Colors.green),
                    const SizedBox(height: 4),
                    _RowMini(icon: Icons.arrow_upward, label: 'Pengeluaran',
                        amount: pengeluaran, color: Colors.red),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RowMini extends StatelessWidget {
  final IconData icon;
  final String label;
  final double amount;
  final Color color;

  const _RowMini({required this.icon, required this.label, required this.amount, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text('$label ', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        Text(
          NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(amount),
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
        ),
      ],
    );
  }
}

class _TransaksiItem extends StatelessWidget {
  final TransaksiModel t;
  final ThemeData theme;

  const _TransaksiItem({required this.t, required this.theme});

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('dd MMM yyyy', 'id');
    final icon = t.tipe == 'pemasukan' ? Icons.arrow_downward : Icons.arrow_upward;
    final color = t.tipe == 'pemasukan' ? Colors.green : Colors.red;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: theme.colorScheme.surfaceContainerLow,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.pushNamed(context, '/edit', arguments: t),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.judul,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(t.kategori,
                                style: TextStyle(
                                    fontSize: 11, color: theme.colorScheme.onSecondaryContainer)),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.calendar_today, size: 11, color: Colors.grey[400]),
                          const SizedBox(width: 4),
                          Text(formatter.format(t.tanggal),
                              style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                        ],
                      ),
                    ],
                  ),
                ),
                Text(
                  NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0)
                      .format(t.jumlah),
                  style: TextStyle(
                      color: color, fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wallet_outlined, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 24),
            Text('Belum Ada Transaksi',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey[600])),
            const SizedBox(height: 8),
            Text('Mulai catat pemasukan dan pengeluaran\nyou dengan menekan tombol +',
                textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[400], fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
