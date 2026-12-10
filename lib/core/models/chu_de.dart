class ChuDe {
  const ChuDe({
    this.maChuDe,
    required this.tenChuDe,
    this.moTa,
    this.thuTuHienThi = 0,
  });

  final int? maChuDe;
  final String tenChuDe;
  final String? moTa;
  final int thuTuHienThi;

  factory ChuDe.fromMap(Map<String, Object?> map) {
    return ChuDe(
      maChuDe: map['MaChuDe'] as int?,
      tenChuDe: map['TenChuDe'] as String,
      moTa: map['MoTa'] as String?,
      thuTuHienThi: map['ThuTuHienThi'] as int,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (maChuDe != null) 'MaChuDe': maChuDe,
      'TenChuDe': tenChuDe,
      'MoTa': moTa,
      'ThuTuHienThi': thuTuHienThi,
    };
  }
}
