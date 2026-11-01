import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

/// Full-screen preview of the printable Doctor Report PDF, generated
/// on-device. Print and share actions come from the preview itself.
class DoctorReportPdfPage extends StatelessWidget {
  const DoctorReportPdfPage({super.key, required this.bytes});

  final Uint8List bytes;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Doctor Report PDF')),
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
