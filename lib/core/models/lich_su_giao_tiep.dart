class LichSuGiaoTiep {
  const LichSuGiaoTiep({
    this.maLichSu,
    required this.maNguoiDung,
    this.maKyHieu,
    required this.noiDungDaPhat,
    this.daKichHoatSOS = false,
    required this.thoiGianPhat,
  });

  final int? maLichSu;
  final int maNguoiDung;
  final int? maKyHieu;
  final String noiDungDaPhat;
  final bool daKichHoatSOS;
  final DateTime thoiGianPhat;

  factory LichSuGiaoTiep.fromMap(Map<String, Object?> map) {
    return LichSuGiaoTiep(
      maLichSu: map['MaLichSu'] as int?,
      maNguoiDung: map['MaNguoiDung'] as int,
      maKyHieu: map['MaKyHieu'] as int?,
      noiDungDaPhat: map['NoiDungDaPhat'] as String,
      daKichHoatSOS: (map['DaKichHoatSOS'] as int) == 1,
      thoiGianPhat: DateTime.parse(map['ThoiGianPhat'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (maLichSu != null) 'MaLichSu': maLichSu,
      'MaNguoiDung': maNguoiDung,
      'MaKyHieu': maKyHieu,
      'NoiDungDaPhat': noiDungDaPhat,
      'DaKichHoatSOS': daKichHoatSOS ? 1 : 0,
      'ThoiGianPhat': thoiGianPhat.toIso8601String(),
    };
  }
}
