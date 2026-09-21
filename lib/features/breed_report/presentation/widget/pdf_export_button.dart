import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/pdf_generator_service.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class PDFExportButton extends HookWidget {
  const PDFExportButton({
    required this.markdownContent,
    required this.title,
    super.key,
    this.subtitle,
    this.onSuccess,
    this.onError,
  });
  final String markdownContent;
  final String title;
  final String? subtitle;
  final VoidCallback? onSuccess;
  final void Function(String)? onError;

  @override
  Widget build(BuildContext context) {
    final isLoading = useState(false);
    final PDFGeneratorService pdfService = useMemoized(sl.call);
    final l10n = context.l10n;
    final copy = PdfCopy(
      tagline: l10n.pdfTagline,
      fileSuffix: l10n.pdfFileSuffix,
      pageLabel: l10n.pdfPage,
      shareSubject: l10n.pdfShareSubject,
      shareText: l10n.pdfShareText,
    );

    Future<void> performExport({
      required Future<void> Function() action,
      required String successMessage,
    }) async {
      isLoading.value = true;

      final navigator = Navigator.of(context);
      final scaffoldMessenger = ScaffoldMessenger.of(context);

      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 16),
              Text(l10n.pdfGenerating),
            ],
          ),
        ),
      ).ignore();

      try {
        await action();

        navigator.pop();

        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: Text(successMessage),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
        onSuccess?.call();
      } on Exception {
        navigator.pop();

        final errorMsg = l10n.pdfExportFailed;
        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: AppColors.error,
          ),
        );

        onError?.call(errorMsg);
      } finally {
        isLoading.value = false;
      }
    }

    Widget buildOption({
      required IconData icon,
      required String label,
      required String subtitle,
      required VoidCallback onTap,
      bool isCancel = false,
    }) {
      return ListTile(
        leading: Icon(
          icon,
          color: isCancel ? Colors.grey : AppColors.primary,
        ),
        title: Text(label),
        subtitle: subtitle.isNotEmpty ? Text(subtitle) : null,
        onTap: isLoading.value ? null : onTap,
        enabled: !isLoading.value,
      );
    }

    void showExportMenu() {
      showModalBottomSheet<void>(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (sheetContext) => Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.pdfExportReport,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 20),
              buildOption(
                icon: Icons.download,
                label: l10n.pdfDownload,
                subtitle: l10n.pdfDownloadSubtitle,
                onTap: () {
                  Navigator.pop(sheetContext);

                  performExport(
                    action: () => pdfService.generateAndDownloadPDF(
                      markdownContent: markdownContent,
                      title: title,
                      copy: copy,
                      subtitle: subtitle,
                    ),
                    successMessage: l10n.pdfDownloadSuccess,
                  ).ignore();
                },
              ),
              const SizedBox(height: 12),
              buildOption(
                icon: Icons.share,
                label: l10n.pdfShare,
                subtitle: l10n.pdfShareSubtitle,
                onTap: () {
                  Navigator.pop(sheetContext);

                  performExport(
                    action: () => pdfService.sharePDF(
                      markdownContent: markdownContent,
                      title: title,
                      copy: copy,
                      subtitle: subtitle,
                    ),
                    successMessage: l10n.pdfShareSuccess,
                  ).ignore();
                },
              ),
              const SizedBox(height: 12),
              buildOption(
                icon: Icons.close,
                label: l10n.cancel,
                subtitle: '',
                onTap: () => Navigator.pop(sheetContext),
                isCancel: true,
              ),
            ],
          ),
        ),
      ).ignore();
    }

    return FloatingActionButton(
      onPressed: showExportMenu,
      backgroundColor: AppColors.primary,
      child: const Icon(Icons.share),
    );
  }
}
