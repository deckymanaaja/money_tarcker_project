class TransaksiModel {
  final int? id;
  final String judul;
  final String kategori;
  final double jumlah;
  final String tipe;
  final DateTime tanggal;

  TransaksiModel({
    this.id,
    required this.judul,
    required this.kategori,
    required this.jumlah,
    required this.tipe,
    required this.tanggal,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'judul': judul,
      'kategori': kategori,
      'jumlah': jumlah,
      'tipe': tipe,
      'tanggal': tanggal.toIso8601String(),
    };
  }

  factory TransaksiModel.fromMap(Map<String, dynamic> map) {
    return TransaksiModel(
      id: map['id'] as int?,
      judul: map['judul'] as String,
      kategori: map['kategori'] as String,
      jumlah: (map['jumlah'] as num).toDouble(),
      tipe: map['tipe'] as String,
      tanggal: DateTime.parse(map['tanggal'] as String),
    );
  }

  TransaksiModel copyWith({
    int? id,
    String? judul,
    String? kategori,
    double? jumlah,
    String? tipe,
    DateTime? tanggal,
  }) {
    return TransaksiModel(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      kategori: kategori ?? this.kategori,
      jumlah: jumlah ?? this.jumlah,
      tipe: tipe ?? this.tipe,
      tanggal: tanggal ?? this.tanggal,
    );
  }
}
