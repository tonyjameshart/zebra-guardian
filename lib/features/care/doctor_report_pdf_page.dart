import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../l10n/app_language.dart';

/// Full-screen preview of a printable report PDF, generated
/// on-device. Print and share actions come from the preview itself.
/// Built for the Doctor Report; the daily log report reuses it
/// with its own title (2026-12-04) — one preview surface for every
/// patient report.
class DoctorReportPdfPage extends StatelessWidget {
  const DoctorReportPdfPage({super.key, required this.bytes, this.title});

  final Uint8List bytes;

  /// App-bar title override; defaults to the Doctor Report title.
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title ?? context.strings.doctorReportPdfTitle),
      ),
      body: PdfPreview(
        build: (_) async => bytes,
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
        pdfFileName: 'doctor-report.pdf',
      ),
    );
  }
}
