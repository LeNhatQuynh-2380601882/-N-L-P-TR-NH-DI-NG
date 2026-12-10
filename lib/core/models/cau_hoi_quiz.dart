class CauHoiQuiz {
  const CauHoiQuiz({
    this.maCauHoi,
    required this.maKyHieu,
    required this.loaiCauHoi,
    required this.noiDungCauHoi,
    this.dapAnA,
    this.dapAnB,
    this.dapAnC,
    this.dapAnD,
    required this.dapAnDung,
  });

  final int? maCauHoi;
  final int maKyHieu;
  final String loaiCauHoi;
  final String noiDungCauHoi;
  final String? dapAnA;
  final String? dapAnB;
  final String? dapAnC;
  final String? dapAnD;
  final String dapAnDung;

  factory CauHoiQuiz.fromMap(Map<String, Object?> map) {
    return CauHoiQuiz(
      maCauHoi: map['MaCauHoi'] as int?,
      maKyHieu: map['MaKyHieu'] as int,
      loaiCauHoi: map['LoaiCauHoi'] as String,
      noiDungCauHoi: map['NoiDungCauHoi'] as String,
      dapAnA: map['DapAnA'] as String?,
      dapAnB: map['DapAnB'] as String?,
      dapAnC: map['DapAnC'] as String?,
      dapAnD: map['DapAnD'] as String?,
      dapAnDung: map['DapAnDung'] as String,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (maCauHoi != null) 'MaCauHoi': maCauHoi,
      'MaKyHieu': maKyHieu,
      'LoaiCauHoi': loaiCauHoi,
      'NoiDungCauHoi': noiDungCauHoi,
      'DapAnA': dapAnA,
      'DapAnB': dapAnB,
      'DapAnC': dapAnC,
      'DapAnD': dapAnD,
      'DapAnDung': dapAnDung,
    };
  }
}
