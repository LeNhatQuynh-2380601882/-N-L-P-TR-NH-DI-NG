class KetQuaLuyenTap {
  const KetQuaLuyenTap({
    this.maKetQua,
    required this.maNguoiDung,
    required this.maChuDe,
    required this.tongSoCau,
    required this.soCauDung,
    required this.thoiGianHoanThanh,
  });

  final int? maKetQua;
  final int maNguoiDung;
  final int maChuDe;
  final int tongSoCau;
  final int soCauDung;
  final DateTime thoiGianHoanThanh;

  factory KetQuaLuyenTap.fromMap(Map<String, Object?> map) {
    return KetQuaLuyenTap(
      maKetQua: map['MaKetQua'] as int?,
      maNguoiDung: map['MaNguoiDung'] as int,
      maChuDe: map['MaChuDe'] as int,
      tongSoCau: map['TongSoCau'] as int,
      soCauDung: map['SoCauDung'] as int,
      thoiGianHoanThanh: DateTime.parse(map['ThoiGianHoanThanh'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (maKetQua != null) 'MaKetQua': maKetQua,
      'MaNguoiDung': maNguoiDung,
      'MaChuDe': maChuDe,
      'TongSoCau': tongSoCau,
      'SoCauDung': soCauDung,
      'ThoiGianHoanThanh': thoiGianHoanThanh.toIso8601String(),
    };
  }
}
