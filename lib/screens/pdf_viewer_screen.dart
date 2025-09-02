import 'package:flutter/material.dart';
import 'package:flutter_cached_pdfview/flutter_cached_pdfview.dart';

class PDFViewerScreen extends StatelessWidget {
  final String pdfUrl;
  const PDFViewerScreen({super.key, required this.pdfUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PDF Viewer')),
      body: PDF().cachedFromUrl(
        pdfUrl,
        placeholder: (progress) =>
            Center(child: Text('Loading... $progress %')),
        errorWidget: (error) => Center(child: Text(error.toString())),
      ),
    );
  }
}
