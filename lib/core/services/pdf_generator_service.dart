import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

class PDFGeneratorService {
  static const String _appName = 'Dogality';
  static const String _appTagline = 'Find Your Perfect Match';

  Future<File> generateAndDownloadPDF({
    required String markdownContent,
    required String title,
    String? subtitle,
  }) async {
    try {
      final pdf = pw.Document();

      final paragraphs = _parseMarkdown(markdownContent);

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          header: (context) => _buildHeader(title, subtitle),
          footer: _buildFooter,
          build: (context) => paragraphs,
        ),
      );

      final dir = await getApplicationDocumentsDirectory();
      final fileName = _sanitizeFileName('${title}_Report.pdf');
      final file = File('${dir.path}/$fileName');

      await file.writeAsBytes(await pdf.save());
      return file;
    } catch (e) {
      throw Exception('Failed to generate PDF: $e');
    }
  }

  Future<File> generatePDFForShare({
    required String markdownContent,
    required String title,
    String? subtitle,
  }) async {
    try {
      final pdf = pw.Document();
      final paragraphs = _parseMarkdown(markdownContent);

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          header: (context) => _buildHeader(title, subtitle),
          footer: _buildFooter,
          build: (context) => paragraphs,
        ),
      );

      final dir = await getTemporaryDirectory();
      final fileName = _sanitizeFileName('${title}_Report.pdf');
      final file = File('${dir.path}/$fileName');

      await file.writeAsBytes(await pdf.save());
      return file;
    } catch (e) {
      throw Exception('Failed to generate PDF for share: $e');
    }
  }

  Future<void> sharePDF({
    required String markdownContent,
    required String title,
    String? subtitle,
  }) async {
    try {
      final file = await generatePDFForShare(
        markdownContent: markdownContent,
        title: title,
        subtitle: subtitle,
      );

      final xFiles = [XFile(file.path, mimeType: 'application/pdf')];

      await SharePlus.instance.share(
        ShareParams(
          files: xFiles,
          subject: '$title - Dogality Report',
          text: 'Check out this $title report from Dogality!',
        ),
      );
    } catch (e) {
      throw Exception('Failed to share PDF: $e');
    }
  }

  List<pw.Widget> _parseMarkdown(String content) {
    final lines = content.split('\n');
    final widgets = <pw.Widget>[];
    var i = 0;

    while (i < lines.length) {
      final line = lines[i];

      if (line.startsWith('# ')) {
        widgets
          ..add(
            pw.SizedBox(height: 20),
          )
          ..add(
            pw.Text(
              line.replaceFirst('# ', ''),
              style: pw.TextStyle(
                fontSize: 28,
                fontWeight: pw.FontWeight.bold,
                color: const PdfColor.fromInt(0xFF2180A8),
              ),
            ),
          )
          ..add(pw.SizedBox(height: 12));

        i++;

        continue;
      }

      if (line.startsWith('## ')) {
        widgets
          ..add(
            pw.SizedBox(height: 16),
          )
          ..add(
            pw.Text(
              line.replaceFirst('## ', ''),
              style: pw.TextStyle(
                fontSize: 20,
                fontWeight: pw.FontWeight.bold,
                color: const PdfColor.fromInt(0xFF2180A8),
              ),
            ),
          )
          ..add(pw.SizedBox(height: 10));

        i++;

        continue;
      }

      if (line.startsWith('### ')) {
        widgets
          ..add(
            pw.SizedBox(height: 12),
          )
          ..add(
            pw.Text(
              line.replaceFirst('### ', ''),
              style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
                color: const PdfColor.fromInt(0xFF2180A8),
              ),
            ),
          )
          ..add(pw.SizedBox(height: 8));

        i++;

        continue;
      }

      if (line.startsWith('- ')) {
        widgets.add(
          pw.Padding(
            padding: const pw.EdgeInsets.only(left: 20, bottom: 6),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  '• ',
                  style: const pw.TextStyle(fontSize: 12),
                ),
                pw.SizedBox(width: 8),
                pw.Expanded(
                  child: pw.Text(
                    line.replaceFirst('- ', ''),
                    style: const pw.TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
        );

        i++;

        continue;
      }

      if (RegExp(r'^\d+\. ').hasMatch(line)) {
        final match = RegExp(r'^(\d+)\. (.*)').firstMatch(line);
        if (match != null) {
          widgets.add(
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: 20, bottom: 6),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    '${match.group(1)}. ',
                    style: const pw.TextStyle(fontSize: 11),
                  ),
                  pw.SizedBox(width: 8),
                  pw.Expanded(
                    child: pw.Text(
                      match.group(2) ?? '',
                      style: const pw.TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        i++;

        continue;
      }

      if (line.trim().isNotEmpty) {
        widgets.add(
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 10),
            child: pw.Text(
              line,
              textAlign: pw.TextAlign.justify,
              style: const pw.TextStyle(fontSize: 11, height: 1.5),
            ),
          ),
        );

        i++;

        continue;
      }

      if (line.isEmpty) {
        widgets.add(pw.SizedBox(height: 6));
        i++;
        continue;
      }

      i++;
    }

    return widgets;
  }

  pw.Widget _buildHeader(String title, String? subtitle) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 20),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(
            color: PdfColor.fromInt(0xFF2180A8),
            width: 2,
          ),
        ),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            _appName,
            style: pw.TextStyle(
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor.fromInt(0xFF2180A8),
            ),
          ),
          pw.Text(
            _appTagline,
            style: pw.TextStyle(
              fontSize: 10,
              color: const PdfColor.fromInt(0xFF626C7C),
              fontStyle: pw.FontStyle.italic,
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor.fromInt(0xFF1F2121),
            ),
          ),
          if (subtitle != null)
            pw.Text(
              subtitle,
              style: const pw.TextStyle(
                fontSize: 10,
                color: PdfColors.grey700,
              ),
            ),
        ],
      ),
    );
  }

  pw.Widget _buildFooter(pw.Context context) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      margin: const pw.EdgeInsets.only(top: 20),
      padding: const pw.EdgeInsets.only(top: 10),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          top: pw.BorderSide(
            color: PdfColor.fromInt(0xFFC5C5C5),
          ),
        ),
      ),
      child: pw.Text(
        'Page ${context.pageNumber} of ${context.pagesCount}',
        style: const pw.TextStyle(
          fontSize: 9,
          color: PdfColors.grey700,
        ),
      ),
    );
  }

  String _sanitizeFileName(String fileName) {
    return fileName
        .replaceAll(RegExp(r'[<>:"/\\|?*]'), '_')
        .replaceAll(' ', '_');
  }
}
