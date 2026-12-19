import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../modul_06/models/sesi_pengguna.dart';
import 'sesi_repository.dart';

class PrefsSesiRepository implements SesiRepository {
  static const String kunciSesi = 'sesi_pengguna';

  final Future<SharedPreferences> _prefs =
      SharedPreferences.getInstance();

  @override
  String get nama => 'SharedPreferences';

  @override
  String get keterangan =>
      'Sesi disimpan dalam preferensi biasa dan token dapat dibaca melalui API.';

  @override
  bool get bertahanSetelahRestart => true;

  @override
  Future<SesiPengguna?> baca() async {
    final SharedPreferences prefs = await _prefs;
    final String? mentah = prefs.getString(kunciSesi);

    if (mentah == null) return null;

    try {
      final dynamic hasil = jsonDecode(mentah);

      if (hasil is! Map<String, dynamic>) {
        await prefs.remove(kunciSesi);
        return null;
      }

      return SesiPengguna.fromJson(hasil);
    } on FormatException {
      await prefs.remove(kunciSesi);
      return null;
    }
  }

  @override
  Future<void> simpan(SesiPengguna sesi) async {
    final SharedPreferences prefs = await _prefs;

    await prefs.setString(
      kunciSesi,
      jsonEncode(sesi.toJson()),
    );
  }

  @override
  Future<void> hapus() async {
    final SharedPreferences prefs = await _prefs;
    await prefs.remove(kunciSesi);
  }

  @override
  Future<bool> adaSesi() async {
    return await baca() != null;
  }

  @override
  Future<String?> intipMentah() async {
    final SharedPreferences prefs = await _prefs;

    // Demonstrasi ini memperlihatkan bahwa adapter preferensi dapat
    // mengembalikan nilai token melalui API biasa.
    return prefs.getString(kunciSesi);
  }
}
