import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:audioplayers/audioplayers.dart';
import '../config/theme.dart';
import '../widgets/ad_banner.dart';
import '../config/constants.dart';
import '../config/routes.dart';
import '../providers/profile_provider.dart';
import '../providers/course_provider.dart';
import '../providers/quiz_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/progress_ring.dart';
import '../widgets/powered_by_footer.dart';
import '../widgets/confetti_animation.dart';

class PracticeResultScreen extends StatefulWidget {
  final int totalQuestions;
  final int correctAnswers;
  final String courseCode;
  final String courseId;
  final int bestCombo;
  final int xpEarned;
  final int coinsEarned;
  final double multiplier;

  const PracticeResultScreen({
    super.key,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.courseCode,
    required this.courseId,
    required this.bestCombo,
    required this.xpEarned,
    required this.coinsEarned,
    required this.multiplier,
  });

  @override
  State<PracticeResultScreen> createState() => _PracticeResultScreenState();
}

class _PracticeResultScreenState extends State<PracticeResultScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _scaleAnimation = CurvedAnimation(parent: _animController, curve: Curves.elasticOut);
    _animController.forward();
    _playCompletionSound();
  }

  @override
  void dispose() {
    _animController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playCompletionSound() async {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    if (!settings.settings.soundOn) return;
    final score = _scorePercentage;
    if (score >= 80) {
      await _audioPlayer.play(AssetSource('sounds/applause.wav'));
    } else if (score >= 45) {
      await _audioPlayer.play(AssetSource('sounds/correct.wav'));
    } else {
      await _audioPlayer.play(AssetSource('sounds/fail.wav'));
    }
  }

  int get _scorePercentage => widget.totalQuestions == 0
      ? 0
      : ((widget.correctAnswers / widget.totalQuestions) * 100).round();

  String _formatTime(int totalSeconds) {
    final minutes = (totalSeconds / 60).floor();
    final seconds = totalSeconds % 60;
    return '${minutes}m ${seconds}s';
  }`r`n`r`n
  @override
  Widget build(BuildContext context) {
    AppThemeScope.of(context);
    final profile = context.watch<ProfileProvider>().profile;
    final nickname = profile?.nickname ?? 'Student';
    final isPassed = _scorePercentage >= 45;
    final isHigh = _scorePercentage >= 80;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Practice Result', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            ConfettiAnimation(show: _scorePercentage >= 80),
            ListView(
          padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 12.0),
          children: [
            const SizedBox(height: 12.0),

            Center(
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: ProgressRing(
                  percentage: _scorePercentage / 100.0,
                  size: 130.0,
                  strokeWidth: 12.0,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$_scorePercentage%',
                        style: const TextStyle(fontSize: 28.0, fontWeight: FontWeight.w900, color: AppColors.primary),
                      ),
                      Text(
                        'CORRECT',
                        style: TextStyle(
                          fontSize: 10.0,
                          fontWeight: FontWeight.bold,
                          color: isHigh ? AppColors.accent : (isPassed ? AppColors.correct : AppColors.secondary),
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32.0),

            Container(
              decoration: BoxDecoration(
                color: isHigh ? AppColors.xpLight : (isPassed ? AppColors.correctLight : AppColors.incorrectLight),
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(
                  color: isHigh ? AppColors.xp : (isPassed ? AppColors.correct : AppColors.destructive),
                  width: 1,
                ),
              ),
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Icon(
                    isHigh ? Icons.stars_rounded : (isPassed ? Icons.emoji_events_rounded : Icons.school_rounded),
                    color: isHigh ? AppColors.xp : (isPassed ? AppColors.correct : AppColors.destructive),
                    size: 24.0,
                  ),
                  const SizedBox(width: 14.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isHigh ? 'Excellent Work!' : (isPassed ? 'Good Progress!' : 'Keep Practicing!'),
                          style: TextStyle(fontWeight: FontWeight.bold, color: isHigh ? AppColors.xp : (isPassed ? AppColors.correct : AppColors.destructive)),
                        ),
                        const SizedBox(height: 2.0),
                        Text(
                          isHigh
                              ? 'Outstanding performance! You nailed most of the questions.'
                              : (isPassed ? 'Nice work! Review the ones you missed.' : 'Practice makes perfect. Try again to improve!'),
                          style: TextStyle(fontSize: 12.0, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24.0),

            Text('Session Summary', style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
            const SizedBox(height: 12.0),
            Container(
              decoration: BoxDecoration(
                color: AppColors.glassBg,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: AppColors.glassBorder, width: 1),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Column(
                children: [
                  _buildStatRow('Course', widget.courseCode),
                  Divider(height: 1, color: AppColors.divider),
                  _buildStatRow('Questions Attempted', '${widget.totalQuestions}'),
                  Divider(height: 1, color: AppColors.divider),
                  _buildStatRow('Correct Answers', '${widget.correctAnswers}'),
                  Divider(height: 1, color: AppColors.divider),
                  if (widget.bestCombo >= 3) ...[
                    _buildStatRow('Best Combo', '${widget.bestCombo}x \u{1F525}'),
                    Divider(height: 1, color: AppColors.divider),
                  ],
                  if (widget.multiplier > 1.0) ...[
                    _buildStatRow('Multiplier', 'x${widget.multiplier.toStringAsFixed(1)}'),
                    Divider(height: 1, color: AppColors.divider),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24.0),

            Text('Rewards Earned', style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
            const SizedBox(height: 12.0),
            Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.xpLight,
                      borderRadius: BorderRadius.circular(14.0),
                      border: Border.all(color: AppColors.xp.withOpacity(0.3)),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('XP Earned', style: TextStyle(color: AppColors.textMuted, fontSize: 11.0, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4.0),
                        Text('+$widget.xpEarned XP', style: const TextStyle(color: AppColors.xp, fontSize: 18.0, fontWeight: FontWeight.w900)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.coinsLight,
                      borderRadius: BorderRadius.circular(14.0),
                      border: Border.all(color: AppColors.coins.withOpacity(0.3)),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Coins Reward', style: TextStyle(color: AppColors.textMuted, fontSize: 11.0, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4.0),
                        Text('+${widget.coinsEarned}', style: const TextStyle(color: AppColors.coins, fontSize: 18.0, fontWeight: FontWeight.w900)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 36.0),

            SizedBox(
              width: double.infinity,
              height: 50.0,
              child: ElevatedButton.icon(
                onPressed: () {
                  final courseProvider = Provider.of<CourseProvider>(context, listen: false);
                  final quizProvider = Provider.of<QuizProvider>(context, listen: false);
                  final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
                  final course = courseProvider.courses.firstWhere(
                    (c) => c.id == widget.courseId,
                    orElse: () => courseProvider.courses.first,
                  );
                  Navigator.of(context).popUntil((route) => route.isFirst);
                  quizProvider.startSession(
                    course: course,
                    mode: QuizMode.practice,
                    soundOn: settingsProvider.settings.soundOn,
                  ).then((_) {
                    Navigator.pushNamed(context, AppRoutes.practice);
                  });
                },
                icon: const Icon(Icons.replay_rounded, size: 20),
                label: const Text('Retake Practice', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.0)),
                ),
              ),
            ),
            const SizedBox(height: 10.0),

            SizedBox(
              width: double.infinity,
              height: 50.0,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pushNamed(context, AppRoutes.home),
                icon: const Icon(Icons.print_rounded, color: AppColors.primary, size: 18),
                label: const Text('Print Result', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 10.0),

            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 50.0,
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pushNamed(context, AppRoutes.practice),
                      icon: const Icon(Icons.share_rounded, color: AppColors.accent, size: 18),
                      label: const Text('Share', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: SizedBox(
                    height: 50.0,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.onPrimary,
                      ),
                      child: const Text('Home', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
            ),

            const PoweredByFooter(),
          ],
        ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 13.5, fontWeight: FontWeight.bold)),
          Text(value, style: const TextStyle(color: AppColors.primary, fontSize: 13.5, fontWeight: FontWeight.w800)),
        ],
      ),
    
      bottomNavigationBar: const AdBanner(),
  }
}





