import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';
import '../core/theme.dart';
import '../core/providers.dart';
import '../core/localization.dart';
import 'widgets/native_ad_widget.dart';

class AlertScreen extends ConsumerWidget {
  const AlertScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    String s(key) => LocalizationService.getString(lang, key);
    final prayerDataAsync = ref.watch(prayerDataProvider);

    return Scaffold(
      backgroundColor: AppColors.sereneGreen,
      body: prayerDataAsync.when(
        data: (data) => _buildBody(context, data, s),
        loading: () => const Center(child: CircularProgressIndicator(color: Colors.white)),
        error: (err, stack) => Center(child: Text("Error: $err", style: const TextStyle(color: Colors.white))),
      ),
    );
  }

  Widget _buildBody(BuildContext context, dynamic data, Function s) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.sereneGreen,
            AppColors.sereneGreen.withValues(alpha: 0.8),
          ],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            // Lottie Animation for Prayer
            SizedBox(
              height: 250,
              child: Lottie.network(
                'https://assets9.lottiefiles.com/packages/lf20_at6kyv8b.json', // Mosque/Prayer animation
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.mosque, size: 100, color: Colors.white),
              ),
            ),
            const SizedBox(height: 40),
            Text(
              s('next_prayer'),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 18,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              data.nextPrayerName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 48,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              data.nextPrayerTime,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 24,
                fontWeight: FontWeight.w300,
              ),
            ),
            const Spacer(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: NativeAdWidget(isSmall: true),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                children: [
                  _buildActionButton(
                    label: s('dismiss'),
                    onTap: () => Navigator.pop(context),
                    isPrimary: true,
                  ),
                  const SizedBox(height: 16),
                  _buildActionButton(
                    label: s('snooze'),
                    onTap: () => Navigator.pop(context),
                    isPrimary: false,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({required String label, required VoidCallback onTap, required bool isPrimary}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isPrimary ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: isPrimary ? null : Border.all(color: Colors.white.withValues(alpha: 0.3)),
          boxShadow: isPrimary
              ? [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 4))]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isPrimary ? AppColors.sereneGreen : Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
