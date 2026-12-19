import 'package:flutter/foundation.dart';

import '../../../modul_06/models/sesi_pengguna.dart';
import '../../../modul_06/services/auth_api.dart';
import '../repositories/sesi_repository.dart';

enum StatusSesi {
  memeriksa,
  keluar,
  memproses,
  masuk,
  gagal,
  kedaluwarsa,
}

class SesiController extends ChangeNotifier {
  final SesiRepository repository;
  final AuthApi api;
  final DateTime Function() jam;

  StatusSesi _status = StatusSesi.memeriksa;
  SesiPengguna? _sesi;
  String? _pesan;
  bool _disposed = false;

  SesiController({
    required this.repository,
    required this.api,
    DateTime Function()? jam,
  }) : jam = jam ?? DateTime.now;

  StatusSesi get status => _status;
  SesiPengguna? get sesi => _sesi;
  String? get pesan => _pesan;

  bool get sibuk =>
      _status == StatusSesi.memeriksa ||
      _status == StatusSesi.memproses;

  bool get sudahMasuk => _status == StatusSesi.masuk;

  void _ubah(
    StatusSesi status, {
    SesiPengguna? sesi,
    String? pesan,
    bool bersihkanPesan = false,
  }) {
    _status = status;
    _sesi = sesi;
    _pesan = bersihkanPesan ? null : pesan;

    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<void> masuk({
    required String email,
    required String sandi,
    Duration masaBerlaku = const Duration(hours: 2),
  }) async {
    if (_status == StatusSesi.memproses) return;

    _ubah(
      StatusSesi.memproses,
      bersihkanPesan: true,
    );

    try {
      final SesiPengguna hasil = await api.masuk(
        email: email,
        sandi: sandi,
        masaBerlaku: masaBerlaku,
      );

      await repository.simpan(hasil);

      _ubah(
        StatusSesi.masuk,
        sesi: hasil,
      );
    } on AuthException catch (e) {
      _ubah(
        StatusSesi.gagal,
        pesan: e.pesan,
      );
    } catch (_) {
      _ubah(
        StatusSesi.gagal,
        pesan: 'Terjadi kesalahan. Silakan coba lagi.',
      );
    }
  }

  Future<void> keluar() async {
    try {
      await repository.hapus();

      _ubah(
        StatusSesi.keluar,
        bersihkanPesan: true,
      );
    } catch (_) {
      _ubah(
        StatusSesi.gagal,
        pesan: 'Gagal menghapus sesi. Silakan coba lagi.',
      );
    }
  }

  Future<void> pulihkan() async {
    _ubah(
      StatusSesi.memeriksa,
      bersihkanPesan: true,
    );

    try {
      final SesiPengguna? tersimpan = await repository.baca();

      if (tersimpan == null) {
        _ubah(StatusSesi.keluar);
        return;
      }

      if (tersimpan.sudahKedaluwarsa(jam())) {
        await repository.hapus();

        _ubah(
          StatusSesi.kedaluwarsa,
          pesan: 'Sesi Anda sudah berakhir. Silakan masuk kembali.',
        );
        return;
      }

      _ubah(
        StatusSesi.masuk,
        sesi: tersimpan,
      );
    } catch (_) {
      _ubah(
        StatusSesi.gagal,
        pesan: 'Gagal memulihkan sesi.',
      );
    }
  }

  Future<void> perbaruiSesi({
    Duration masaBerlaku = const Duration(hours: 2),
  }) async {
    final SesiPengguna? sekarang = _sesi;

    if (sekarang == null) return;

    if (sekarang.sudahKedaluwarsa(jam())) {
      await repository.hapus();

      _ubah(
        StatusSesi.kedaluwarsa,
        pesan: 'Sesi sudah berakhir dan tidak dapat diperbarui.',
      );
      return;
    }

    try {
      final SesiPengguna baru = await api.perbaruiSesi(
        sekarang,
        masaBerlaku: masaBerlaku,
      );

      await repository.simpan(baru);

      _ubah(
        StatusSesi.masuk,
        sesi: baru,
      );
    } catch (_) {
      _ubah(
        StatusSesi.gagal,
        pesan: 'Gagal memperbarui sesi.',
      );
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
