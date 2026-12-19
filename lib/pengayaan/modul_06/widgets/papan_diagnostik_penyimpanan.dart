import 'package:flutter/material.dart';

import '../repositories/sesi_repository.dart';

class PapanDiagnostikPenyimpanan extends StatefulWidget {
  final SesiRepository repository;

  const PapanDiagnostikPenyimpanan({
    super.key,
    required this.repository,
  });

  @override
  State<PapanDiagnostikPenyimpanan> createState() =>
      _PapanDiagnostikPenyimpananState();
}

class _PapanDiagnostikPenyimpananState
    extends State<PapanDiagnostikPenyimpanan> {
  bool _sedangMengintip = false;
  bool _sudahMengintip = false;
  String? _hasilIntip;
  String? _pesanError;

  Future<void> _intip() async {
    setState(() {
      _sedangMengintip = true;
      _pesanError = null;
    });

    try {
      final String? hasil =
          await widget.repository.intipMentah();

      if (!mounted) return;

      setState(() {
        _hasilIntip = hasil;
        _sudahMengintip = true;
        _sedangMengintip = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _pesanError = 'Gagal membaca informasi penyimpanan.';
        _sedangMengintip = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Diagnostik Penyimpanan Sesi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Text('Metode: ${widget.repository.nama}'),
            const SizedBox(height: 8),

            Text(widget.repository.keterangan),
            const SizedBox(height: 8),

            Text(
              widget.repository.bertahanSetelahRestart
                  ? 'Sesi dapat bertahan setelah aplikasi ditutup.'
                  : 'Sesi tidak bertahan setelah aplikasi ditutup.',
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _sedangMengintip ? null : _intip,
                icon: _sedangMengintip
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.search),
                label: Text(
                  _sedangMengintip
                      ? 'Memeriksa...'
                      : 'Intip Data Mentah',
                ),
              ),
            ),

            if (_sudahMengintip) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: warna.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _hasilIntip ??
                      'Tidak ada data yang dapat ditampilkan melalui API ini.',
                ),
              ),
            ],

            if (_pesanError != null) ...[
              const SizedBox(height: 12),
              Text(
                _pesanError!,
                style: TextStyle(color: warna.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
}