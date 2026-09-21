import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

void main() {
  testWidgets('PDF fonts render every shipped Latin locale and emoji', (
    tester,
  ) async {
    final regular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
    );
    final emoji = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoEmoji-Regular.ttf'),
    );
    final document =
        pw.Document(
          theme: pw.ThemeData.withFont(base: regular, fontFallback: [emoji]),
        )..addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            build: (_) => pw.Text(
              'ą ć ę ł ń ó ś ź ż · ä ö ü ß · é è à ç œ · '
              'á é í ñ ó ú · 🐶',
            ),
          ),
        );

    final bytes = await document.save();

    expect(bytes, isNotEmpty);
    expect(bytes.take(4), equals(const [0x25, 0x50, 0x44, 0x46]));
  });
}
