import 'package:flutter/material.dart';

import '../../../modul_06/models/sesi_pengguna.dart';
import '../controllers/sesi_controller.dart';

class GerbangSesi extends StatefulWidget {
  final SesiController controller;
  final WidgetBuilder form;
  final Widget Function(BuildContext, SesiPengguna) beranda;

  const GerbangSesi({
    super.key,
    required this.controller,
    required this.form,
    required this.beranda,
  });

  @override
  State<GerbangSesi> createState() => _GerbangSesiState();
}

class _GerbangSesiState extends State<GerbangSesi> {
  @override
  void initState() {
    super.initState();
    widget.controller.pulihkan();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, child) {
        final controller = widget.controller;

        if (controller.status == StatusSesi.memeriksa) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (controller.status == StatusSesi.masuk &&
            controller.sesi != null) {
          return widget.beranda(context, controller.sesi!);
        }

        return widget.form(context);
      },
    );
  }
}
