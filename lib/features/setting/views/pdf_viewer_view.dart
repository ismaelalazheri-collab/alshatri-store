import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/widgets/base_app_bar.dart';
import 'package:building_materials/features/setting/data/company_pdf_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pdfx/pdfx.dart';

class PdfViewerView extends StatefulWidget {
  final CompanyPdfModel pdf;

  const PdfViewerView({super.key, required this.pdf});

  @override
  State<PdfViewerView> createState() => _PdfViewerViewState();
}

class _PdfViewerViewState extends State<PdfViewerView> {
  PdfControllerPinch? _pdfController;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    try {
      final data = await rootBundle.load(widget.pdf.assetPath);
      final bytes = data.buffer.asUint8List();
      final documentFuture = PdfDocument.openData(bytes);
      _pdfController = PdfControllerPinch(document: documentFuture);
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() {
        _error = 'حدث خطأ في تحميل الملف: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _pdfController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BaseAppBar(
        size: const Size.fromHeight(kToolbarHeight),
        title: Text(
          widget.pdf.title,
          style: context.textTheme.titleLarge,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64.sp, color: Colors.red),
                    SizedBox(height: 16.h),
                    Text(_error!, style: context.textTheme.bodyMedium, textAlign: TextAlign.center),
                  ],
                ),
              ),
            )
          : _pdfController != null
          ? PdfViewPinch(controller: _pdfController!)
          : const Center(child: Text('لا يمكن تحميل الملف')),
    );
  }
}
