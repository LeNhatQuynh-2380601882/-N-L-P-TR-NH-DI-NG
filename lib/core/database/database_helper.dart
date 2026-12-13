import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'seed_data.dart';

abstract final class TenBang {
  static const String nguoiDung = 'NGUOI_DUNG';
  static const String chuDe = 'CHU_DE';
  static const String kyHieu = 'KY_HIEU';
  static const String buocThucHien = 'BUOC_THUC_HIEN';
  static const String cauHinhCuChi = 'CAU_HINH_CU_CHI';
  static const String lichSuGiaoTiep = 'LICH_SU_GIAO_TIEP';
  static const String cauHoiQuiz = 'CAU_HOI_QUIZ';
  static const String ketQuaLuyenTap = 'KET_QUA_LUYEN_TAP';
}

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _dbName = 'handspeak.db';
  static const int _dbVersion = 1;

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    for (final sql in _createStatements) {
      await db.execute(sql);
    }
  }

  Future<void> seedInitialData() async {
    final db = await database;
    final soKyHieu = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM ${TenBang.kyHieu}'),
        ) ??
        0;
    final soQuiz = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM ${TenBang.cauHoiQuiz}'),
        ) ??
        0;
    if (soKyHieu >= SeedData.kyHieu.length &&
        soQuiz >= SeedData.cauHoiQuiz.length) {
      return;
    }

    final existingBuocKyHieuRows = await db.rawQuery(
      'SELECT DISTINCT MaKyHieu FROM ${TenBang.buocThucHien}',
    );
    final kyHieuDaCoBuoc = existingBuocKyHieuRows
        .map((row) => row['MaKyHieu'])
        .whereType<int>()
        .toSet();

    final batch = db.batch();
    for (final item in SeedData.nguoiDung) {
      batch.insert(
        TenBang.nguoiDung,
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    for (final item in SeedData.chuDe) {
      batch.insert(
        TenBang.chuDe,
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    for (final item in SeedData.kyHieu) {
      batch.insert(
        TenBang.kyHieu,
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    for (final item in SeedData.buocThucHien) {
      if (!kyHieuDaCoBuoc.contains(item.maKyHieu)) {
        batch.insert(TenBang.buocThucHien, item.toMap());
      }
    }
    for (final item in SeedData.cauHoiQuiz) {
      batch.insert(
        TenBang.cauHoiQuiz,
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);
  }

  static const List<String> _createStatements = [
    '''
CREATE TABLE ${TenBang.nguoiDung} (
  MaNguoiDung INTEGER PRIMARY KEY AUTOINCREMENT,
  HoTen TEXT NOT NULL,
  Email TEXT NOT NULL UNIQUE,
  MatKhauHash TEXT NOT NULL,
  VaiTro TEXT NOT NULL DEFAULT 'USER',
  TocDoDocTTS REAL NOT NULL DEFAULT 0.5,
  NgayTao TEXT NOT NULL
)''',
    '''
CREATE TABLE ${TenBang.chuDe} (
  MaChuDe INTEGER PRIMARY KEY AUTOINCREMENT,
  TenChuDe TEXT NOT NULL,
  MoTa TEXT,
  ThuTuHienThi INTEGER NOT NULL DEFAULT 0
)''',
    '''
CREATE TABLE ${TenBang.kyHieu} (
  MaKyHieu INTEGER PRIMARY KEY AUTOINCREMENT,
  MaChuDe INTEGER NOT NULL REFERENCES ${TenBang.chuDe}(MaChuDe),
  MaNhanDienAI TEXT UNIQUE,
  TenKyHieu TEXT NOT NULL,
  YNghiaMacDinh TEXT NOT NULL,
  GiaiThichTamLy TEXT,
  UrlHinhMinhHoa TEXT,
  MucDoKhanCap INTEGER NOT NULL DEFAULT 0
)''',
    '''
CREATE TABLE ${TenBang.buocThucHien} (
  MaBuoc INTEGER PRIMARY KEY AUTOINCREMENT,
  MaKyHieu INTEGER NOT NULL REFERENCES ${TenBang.kyHieu}(MaKyHieu) ON DELETE CASCADE,
  SoThuTuBuoc INTEGER NOT NULL,
  NoiDungHuongDan TEXT NOT NULL,
  UrlAnhBuoc TEXT
)''',
    '''
CREATE TABLE ${TenBang.cauHinhCuChi} (
  MaCauHinh INTEGER PRIMARY KEY AUTOINCREMENT,
  MaNguoiDung INTEGER NOT NULL REFERENCES ${TenBang.nguoiDung}(MaNguoiDung) ON DELETE CASCADE,
  MaKyHieu INTEGER NOT NULL REFERENCES ${TenBang.kyHieu}(MaKyHieu) ON DELETE CASCADE,
  CauThoaiTuyChinh TEXT,
  BatCanhBaoSOS INTEGER NOT NULL DEFAULT 0,
  TrangThaiSuDung INTEGER NOT NULL DEFAULT 1,
  UNIQUE (MaNguoiDung, MaKyHieu)
)''',
    '''
CREATE TABLE ${TenBang.lichSuGiaoTiep} (
  MaLichSu INTEGER PRIMARY KEY AUTOINCREMENT,
  MaNguoiDung INTEGER NOT NULL REFERENCES ${TenBang.nguoiDung}(MaNguoiDung) ON DELETE CASCADE,
  MaKyHieu INTEGER REFERENCES ${TenBang.kyHieu}(MaKyHieu) ON DELETE SET NULL,
  NoiDungDaPhat TEXT NOT NULL,
  DaKichHoatSOS INTEGER NOT NULL DEFAULT 0,
  ThoiGianPhat TEXT NOT NULL
)''',
    '''
CREATE TABLE ${TenBang.cauHoiQuiz} (
  MaCauHoi INTEGER PRIMARY KEY AUTOINCREMENT,
  MaKyHieu INTEGER NOT NULL REFERENCES ${TenBang.kyHieu}(MaKyHieu) ON DELETE CASCADE,
  LoaiCauHoi TEXT NOT NULL,
  NoiDungCauHoi TEXT NOT NULL,
  DapAnA TEXT,
  DapAnB TEXT,
  DapAnC TEXT,
  DapAnD TEXT,
  DapAnDung TEXT NOT NULL
)''',
    '''
CREATE TABLE ${TenBang.ketQuaLuyenTap} (
  MaKetQua INTEGER PRIMARY KEY AUTOINCREMENT,
  MaNguoiDung INTEGER NOT NULL REFERENCES ${TenBang.nguoiDung}(MaNguoiDung) ON DELETE CASCADE,
  MaChuDe INTEGER NOT NULL REFERENCES ${TenBang.chuDe}(MaChuDe),
  TongSoCau INTEGER NOT NULL,
  SoCauDung INTEGER NOT NULL,
  ThoiGianHoanThanh TEXT NOT NULL
)''',
  ];
}
