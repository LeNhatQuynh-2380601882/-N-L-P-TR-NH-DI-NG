class CauHinhCuChi {
  const CauHinhCuChi({
    this.maCauHinh,
    required this.maNguoiDung,
    required this.maKyHieu,
    this.cauThoaiTuyChinh,
    this.batCanhBaoSOS = false,
    this.trangThaiSuDung = true,
  });

  final int? maCauHinh;
  final int maNguoiDung;
  final int maKyHieu;
  final String? cauThoaiTuyChinh;
  final bool batCanhBaoSOS;
  final bool trangThaiSuDung;

  factory CauHinhCuChi.fromMap(Map<String, Object?> map) {
    return CauHinhCuChi(
      maCauHinh: map['MaCauHinh'] as int?,
      maNguoiDung: map['MaNguoiDung'] as int,
      maKyHieu: map['MaKyHieu'] as int,
      cauThoaiTuyChinh: map['CauThoaiTuyChinh'] as String?,
      batCanhBaoSOS: (map['BatCanhBaoSOS'] as int) == 1,
      trangThaiSuDung: (map['TrangThaiSuDung'] as int) == 1,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (maCauHinh != null) 'MaCauHinh': maCauHinh,
      'MaNguoiDung': maNguoiDung,
      'MaKyHieu': maKyHieu,
      'CauThoaiTuyChinh': cauThoaiTuyChinh,
      'BatCanhBaoSOS': batCanhBaoSOS ? 1 : 0,
      'TrangThaiSuDung': trangThaiSuDung ? 1 : 0,
    };
  }
}
