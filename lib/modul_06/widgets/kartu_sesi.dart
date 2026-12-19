import 'package:flutter/material.dart';

import '../models/sesi_pengguna.dart';

class KartuSesi extends StatelessWidget {
  final SesiPengguna sesi;
  final DateTime sekarang;
  final VoidCallback onKeluar;
  final bool sedangKeluar;

  const KartuSesi({
    super.key,
    required this.sesi,
    required this.sekarang,
    required this.onKeluar,
    this.sedangKeluar = false,
  });

  @override
  Widget build(BuildContext context) {
    final Duration sisa = sesi.sisaWaktu(sekarang);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informasi Sesi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.person),
              title: Text(sesi.nama),
              subtitle: Text(sesi.email),
            ),
            ListTile(
              leading: const Icon(Icons.badge),
              title: const Text('Peran'),
              subtitle: Text(SesiPengguna.labelPeran(sesi.peran)),
            ),
            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Sisa masa sesi'),
              subtitle: Text(
                sisa == Duration.zero
                    ? 'Sesi berakhir'
                    : '${sisa.inHours} jam '
                        '${sisa.inMinutes.remainder(60)} menit',
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: sedangKeluar ? null : onKeluar,
                icon: const Icon(Icons.logout),
                label: Text(
                  sedangKeluar ? 'Keluar...' : 'Keluar',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
