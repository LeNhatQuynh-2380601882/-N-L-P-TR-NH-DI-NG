class BuocThucHien {
  const BuocThucHien({
    this.maBuoc,
    required this.maKyHieu,
    required this.soThuTuBuoc,
    required this.noiDungHuongDan,
    this.urlAnhBuoc,
  });

  final int? maBuoc;
  final int maKyHieu;
  final int soThuTuBuoc;
  final String noiDungHuongDan;
  final String? urlAnhBuoc;

  factory BuocThucHien.fromMap(Map<String, Object?> map) {
    return BuocThucHien(
      maBuoc: map['MaBuoc'] as int?,
      maKyHieu: map['MaKyHieu'] as int,
      soThuTuBuoc: map['SoThuTuBuoc'] as int,
      noiDungHuongDan: map['NoiDungHuongDan'] as String,
      urlAnhBuoc: map['UrlAnhBuoc'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (maBuoc != null) 'MaBuoc': maBuoc,
      'MaKyHieu': maKyHieu,
      'SoThuTuBuoc': soThuTuBuoc,
      'NoiDungHuongDan': noiDungHuongDan,
      'UrlAnhBuoc': urlAnhBuoc,
    };
  }
}
