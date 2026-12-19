import 'dart:convert';

import '../../../modul_06/models/sesi_pengguna.dart';
import 'sesi_repository.dart';
import '../storage/penyimpanan_aman.dart';

class AmanSesiRepository implements SesiRepository {
  static const String kunciSesi = 'sesi_pengguna';

  final PenyimpananAman penyimpanan;

  AmanSesiRepository({
    required this.penyimpanan,
  });

  @override
  String get nama => 'Flutter Secure Storage';

  @override
  String get keterangan =>
      'Sesi disimpan menggunakan penyimpanan aman perangkat.';

  @override
  bool get bertahanSetelahRestart => true;

  @override
  Future<SesiPengguna?> baca() async {
    final String? mentah = await penyimpanan.baca(kunciSesi);

    if (mentah == null) return null;

    try {
      final dynamic hasil = jsonDecode(mentah);

      if (hasil is! Map<String, dynamic>) {
        await hapus();
        return null;
      }

      return SesiPengguna.fromJson(hasil);
    } on FormatException {
      await hapus();
      return null;
    }
  }

  @override
  Future<void> simpan(SesiPengguna sesi) async {
    final String data = jsonEncode(sesi.toJson());

    await penyimpanan.tulis(kunciSesi, data);
  }

  @override
  Future<void> hapus() async {
    await penyimpanan.hapus(kunciSesi);
  }

  @override
  Future<bool> adaSesi() async {
    return await baca() != null;
  }

  @override
  Future<String?> intipMentah() =>
      penyimpanan.bacaMentah(kunciSesi);
}