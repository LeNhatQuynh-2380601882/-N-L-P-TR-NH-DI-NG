class KyHieu {
  const KyHieu({
    this.maKyHieu,
    required this.maChuDe,
    this.maNhanDienAI,
    required this.tenKyHieu,
    required this.yNghiaMacDinh,
    this.giaiThichTamLy,
    this.urlHinhMinhHoa,
    this.mucDoKhanCap = false,
  });

  final int? maKyHieu;
  final int maChuDe;
  final String? maNhanDienAI;
  final String tenKyHieu;
  final String yNghiaMacDinh;
  final String? giaiThichTamLy;
  final String? urlHinhMinhHoa;
  final bool mucDoKhanCap;

  factory KyHieu.fromMap(Map<String, Object?> map) {
    return KyHieu(
      maKyHieu: map['MaKyHieu'] as int?,
      maChuDe: map['MaChuDe'] as int,
      maNhanDienAI: map['MaNhanDienAI'] as String?,
      tenKyHieu: map['TenKyHieu'] as String,
      yNghiaMacDinh: map['YNghiaMacDinh'] as String,
      giaiThichTamLy: map['GiaiThichTamLy'] as String?,
      urlHinhMinhHoa: map['UrlHinhMinhHoa'] as String?,
      mucDoKhanCap: (map['MucDoKhanCap'] as int) == 1,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (maKyHieu != null) 'MaKyHieu': maKyHieu,
      'MaChuDe': maChuDe,
      'MaNhanDienAI': maNhanDienAI,
      'TenKyHieu': tenKyHieu,
      'YNghiaMacDinh': yNghiaMacDinh,
      'GiaiThichTamLy': giaiThichTamLy,
      'UrlHinhMinhHoa': urlHinhMinhHoa,
      'MucDoKhanCap': mucDoKhanCap ? 1 : 0,
    };
  }
}
