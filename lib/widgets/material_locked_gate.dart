import 'package:flutter/material.dart';
import '../config/routes.dart';
import '../config/theme.dart';
import '../models/study_material.dart';

/// Paywall shown when a non-Premium user opens a Premium-only material.
///
/// Shared by [PdfViewerScreen] and the native material reader so the pitch
/// stays identical in both places.
class MaterialLockedGate extends StatelessWidget {
  final StudyMaterial material;

  const MaterialLockedGate({super.key, required this.material});

  @override
  Widget build(BuildContext context) {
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
                        'All 37 course-style study-note volumes (14 subjects)'),
                    _buildFeatureItem(
                        '13 JAMB past-question papers (10 subjects)'),
                    _buildFeatureItem(
                        'Post-UTME screening packages (UNILAG, UI, UNILORIN, etc.)'),
                    _buildFeatureItem(
                        'Career Paths: 10 faculty guides, 70+ courses & 240+ careers'),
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
}
