import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

class PdfCopy {
  const PdfCopy({
    required this.tagline,
    required this.fileSuffix,
    required this.pageLabel,
    required this.shareSubject,
    required this.shareText,
  });

  final String tagline;
  final String fileSuffix;
  final String Function(int current, int total) pageLabel;
  final String Function(String title) shareSubject;
  final String Function(String title) shareText;
}

class PDFGeneratorService {
  static const String _appName = 'Dogality';

  Future<({pw.Font regular, pw.Font bold, pw.Font italic, pw.Font emoji})>
  _loadFonts() async {
    final results = await Future.wait([
      rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
      rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
      rootBundle.load('assets/fonts/Roboto-Italic.ttf'),
      rootBundle.load('assets/fonts/NotoEmoji-Regular.ttf'),
    ]);

    return (
      regular: pw.Font.ttf(results[0]),
      bold: pw.Font.ttf(results[1]),
      italic: pw.Font.ttf(results[2]),
      emoji: pw.Font.ttf(results[3]),
    );
  }

  pw.Document _buildDocument({
    required pw.Font regular,
    required pw.Font bold,
    required pw.Font italic,
    required pw.Font emoji,
  }) {
    return pw.Document(
      theme: pw.ThemeData.withFont(
        base: regular,
        bold: bold,
        italic: italic,
        boldItalic: italic,
        fontFallback: [emoji],
      ),
    );
  }

  Future<File> generateAndDownloadPDF({
    required String markdownContent,
    required String title,
    required PdfCopy copy,
    String? subtitle,
  }) async {
    try {
      final fonts = await _loadFonts();
      final pdf =
          _buildDocument(
            regular: fonts.regular,
            bold: fonts.bold,
            italic: fonts.italic,
            emoji: fonts.emoji,
          )..addPage(
            pw.MultiPage(
              pageFormat: PdfPageFormat.a4,
              margin: const pw.EdgeInsets.all(40),
              header: (context) =>
                  _buildHeader(title, subtitle, copy: copy, fonts: fonts),
              footer: (context) =>
                  _buildFooter(context, copy: copy, fonts: fonts),
              build: (context) => _parseMarkdown(markdownContent, fonts: fonts),
            ),
          );

      final dir = await getApplicationDocumentsDirectory();
      final fileName = _sanitizeFileName('${title}_${copy.fileSuffix}.pdf');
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
    required PdfCopy copy,
    String? subtitle,
  }) async {
    try {
      final fonts = await _loadFonts();
      final pdf =
          _buildDocument(
            regular: fonts.regular,
            bold: fonts.bold,
            italic: fonts.italic,
            emoji: fonts.emoji,
          )..addPage(
            pw.MultiPage(
              pageFormat: PdfPageFormat.a4,
              margin: const pw.EdgeInsets.all(40),
              header: (context) =>
                  _buildHeader(title, subtitle, copy: copy, fonts: fonts),
              footer: (context) =>
                  _buildFooter(context, copy: copy, fonts: fonts),
              build: (context) => _parseMarkdown(markdownContent, fonts: fonts),
            ),
          );

      final dir = await getTemporaryDirectory();
      final fileName = _sanitizeFileName('${title}_${copy.fileSuffix}.pdf');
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
    required PdfCopy copy,
    String? subtitle,
  }) async {
    try {
      final file = await generatePDFForShare(
        markdownContent: markdownContent,
        title: title,
        copy: copy,
        subtitle: subtitle,
      );

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/pdf')],
          subject: copy.shareSubject(title),
          text: copy.shareText(title),
        ),
      );
    } catch (e) {
      throw Exception('Failed to share PDF: $e');
    }
  }

  List<pw.Widget> _parseMarkdown(
    String content, {
    required ({pw.Font regular, pw.Font bold, pw.Font italic, pw.Font emoji})
    fonts,
  }) {
    final lines = content.split('\n');
    final widgets = <pw.Widget>[];
    var i = 0;

    while (i < lines.length) {
      final line = lines[i];

      if (line.startsWith('# ')) {
        widgets
          ..add(pw.SizedBox(height: 20))
          ..add(
            pw.Text(
              line.replaceFirst('# ', ''),
              style: pw.TextStyle(
                font: fonts.bold,
                fontFallback: [fonts.emoji],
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
          ..add(pw.SizedBox(height: 16))
          ..add(
            pw.Text(
              line.replaceFirst('## ', ''),
              style: pw.TextStyle(
                font: fonts.bold,
                fontFallback: [fonts.emoji],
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
          ..add(pw.SizedBox(height: 12))
          ..add(
            pw.Text(
              line.replaceFirst('### ', ''),
              style: pw.TextStyle(
                font: fonts.bold,
                fontFallback: [fonts.emoji],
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
                  style: pw.TextStyle(
                    font: fonts.regular,
                    fontFallback: [fonts.emoji],
                    fontSize: 12,
                  ),
                ),
                pw.SizedBox(width: 8),
                pw.Expanded(
                  child: pw.Text(
                    line.replaceFirst('- ', ''),
                    style: pw.TextStyle(
                      font: fonts.regular,
                      fontFallback: [fonts.emoji],
                      fontSize: 11,
                    ),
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
                    style: pw.TextStyle(
                      font: fonts.regular,
                      fontFallback: [fonts.emoji],
                      fontSize: 11,
                    ),
                  ),
                  pw.SizedBox(width: 8),
                  pw.Expanded(
                    child: pw.Text(
                      match.group(2) ?? '',
                      style: pw.TextStyle(
                        font: fonts.regular,
                        fontFallback: [fonts.emoji],
                        fontSize: 11,
                      ),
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
              style: pw.TextStyle(
                font: fonts.regular,
                fontFallback: [fonts.emoji],
                fontSize: 11,
                lineSpacing: 1.5,
              ),
            ),
          ),
        );
        i++;
        continue;
      }

      widgets.add(pw.SizedBox(height: 6));
      i++;
    }

    return widgets;
  }

  pw.Widget _buildHeader(
    String title,
    String? subtitle, {
    required PdfCopy copy,
    required ({pw.Font regular, pw.Font bold, pw.Font italic, pw.Font emoji})
    fonts,
  }) {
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
              font: fonts.bold,
              fontFallback: [fonts.emoji],
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor.fromInt(0xFF2180A8),
            ),
          ),
          pw.Text(
            copy.tagline,
            style: pw.TextStyle(
              font: fonts.italic,
              fontFallback: [fonts.emoji],
              fontSize: 10,
              fontStyle: pw.FontStyle.italic,
              color: const PdfColor.fromInt(0xFF626C7C),
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            title,
            style: pw.TextStyle(
              font: fonts.bold,
              fontFallback: [fonts.emoji],
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor.fromInt(0xFF1F2121),
            ),
          ),
          if (subtitle != null)
            pw.Text(
              subtitle,
              style: pw.TextStyle(
                font: fonts.regular,
                fontFallback: [fonts.emoji],
                fontSize: 10,
                color: PdfColors.grey700,
              ),
            ),
        ],
      ),
    );
  }

  pw.Widget _buildFooter(
    pw.Context context, {
    required PdfCopy copy,
    required ({pw.Font regular, pw.Font bold, pw.Font italic, pw.Font emoji})
    fonts,
  }) {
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
        copy.pageLabel(context.pageNumber, context.pagesCount),
        style: pw.TextStyle(
          font: fonts.regular,
          fontFallback: [fonts.emoji],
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
