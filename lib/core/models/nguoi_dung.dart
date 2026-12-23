import 'enums.dart';

class NguoiDung {
  const NguoiDung({
    this.maNguoiDung,
    required this.hoTen,
    required this.email,
    required this.matKhauHash,
    this.vaiTro = VaiTro.user,
    this.tocDoDocTTS = 0.5,
    required this.ngayTao,
  });

  final int? maNguoiDung;
  final String hoTen;
  final String email;
  final String matKhauHash;
  final String vaiTro;
  final double tocDoDocTTS;
  final DateTime ngayTao;

  factory NguoiDung.fromMap(Map<String, Object?> map) {
    return NguoiDung(
      maNguoiDung: map['MaNguoiDung'] as int?,
      hoTen: map['HoTen'] as String,
      email: map['Email'] as String,
      matKhauHash: map['MatKhauHash'] as String,
      vaiTro: map['VaiTro'] as String,
      tocDoDocTTS: (map['TocDoDocTTS'] as num).toDouble(),
      ngayTao: DateTime.parse(map['NgayTao'] as String),
    );
  }

  NguoiDung copyWith({double? tocDoDocTTS}) {
    return NguoiDung(
      maNguoiDung: maNguoiDung,
      hoTen: hoTen,
      email: email,
      matKhauHash: matKhauHash,
      vaiTro: vaiTro,
      tocDoDocTTS: tocDoDocTTS ?? this.tocDoDocTTS,
      ngayTao: ngayTao,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (maNguoiDung != null) 'MaNguoiDung': maNguoiDung,
      'HoTen': hoTen,
      'Email': email,
      'MatKhauHash': matKhauHash,
      'VaiTro': vaiTro,
      'TocDoDocTTS': tocDoDocTTS,
      'NgayTao': ngayTao.toIso8601String(),
    };
  }
}
