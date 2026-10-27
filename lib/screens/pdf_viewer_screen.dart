import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';
import '../config/theme.dart';
import '../config/routes.dart';
import '../models/study_material.dart';
import '../services/entitlement_service.dart';

class PdfViewerScreen extends StatelessWidget {
  final StudyMaterial material;

  const PdfViewerScreen({
    super.key,
    required this.material,
  });

  @override
  Widget build(BuildContext context) {
    AppThemeScope.of(context);
    final isPremium = EntitlementService.instance.isPremium;
    final isLocked = material.isPremiumOnly && !isPremium;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          material.title,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16.0),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: AppColors.surface,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14.0),
            padding:
                const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
            decoration: BoxDecoration(
              color: isLocked
                  ? AppColors.accent.withOpacity(0.15)
                  : AppColors.correctLight,
              borderRadius: BorderRadius.circular(8.0),
            ),
            alignment: Alignment.center,
            child: Text(
              isLocked ? 'PREMIUM' : 'OFFLINE',
              style: TextStyle(
                color: isLocked ? AppColors.accent : AppColors.correct,
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: isLocked ? _buildLockedGate(context) : _buildPdfRenderer(context),
    );
  }

  Widget _buildLockedGate(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(26.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80.0,
                height: 80.0,
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lock_outline_rounded,
                    color: AppColors.accent, size: 40.0),
              ),
              const SizedBox(height: 20.0),
              Text(
                material.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 20.0,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8.0),
              Text(
                material.subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                    height: 1.4),
              ),
              const SizedBox(height: 24.0),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.glassBg,
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                padding: const EdgeInsets.all(18.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'This material is included in JAMB CBT Premium:',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                          fontSize: 13.5),
                    ),
                    const SizedBox(height: 12.0),
                    _buildFeatureItem(
                        'Complete syllabus volumes for Physics, Chem, Bio & English'),
                    _buildFeatureItem(
                        'Official JAMB Past Questions & Answers PDF collection'),
                    _buildFeatureItem(
                        'Post-UTME screening packages (UNILAG, UI, UNILORIN, etc.)'),
                    _buildFeatureItem(
                        '100% Offline lifetime access on your phone'),
                    _buildFeatureItem('Zero ads or interruptions forever'),
                  ],
                ),
              ),
              const SizedBox(height: 28.0),
              SizedBox(
                width: double.infinity,
                height: 52.0,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.activation);
                  },
                  icon: const Icon(Icons.workspace_premium_rounded),
                  label: const Text(
                    'Unlock Premium (₦1,000 One-Time)',
                    style:
                        TextStyle(fontSize: 15.0, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.0)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_rounded,
              color: AppColors.correct, size: 16.0),
          const SizedBox(width: 8.0),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                  fontSize: 12.5, color: AppColors.textSecondary, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPdfRenderer(BuildContext context) {
    return PdfPreview(
      build: (format) async {
        final byteData = await rootBundle.load(material.assetPath);
        return byteData.buffer.asUint8List();
      },
      allowPrinting: false,
      allowSharing: true,
      canChangeOrientation: false,
      canChangePageFormat: false,
      maxPageWidth: 700,
      previewPageMargin:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      pdfFileName: '${material.title.replaceAll(' ', '_')}.pdf',
      loadingWidget: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: 16.0),
            Text(
              'Opening document offline...',
              style: TextStyle(
                  color: AppColors.primary, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
      onError: (context, error) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline_rounded,
                    color: AppColors.destructive, size: 48.0),
                const SizedBox(height: 12.0),
                Text(
                  'Failed to render PDF',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary),
                ),
                const SizedBox(height: 6.0),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(fontSize: 12.0, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
