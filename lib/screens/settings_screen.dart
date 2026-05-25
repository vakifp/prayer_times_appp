import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';
import '../core/providers.dart';
import '../core/localization.dart';
import '../data/widget_service.dart';
import '../data/notification_service.dart';
import 'widgets/native_ad_widget.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _changeLanguage(WidgetRef ref, String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', lang);
    ref.read(languageProvider.notifier).state = lang;
    
    // Update widget to reflect language change
    final prayerData = ref.read(prayerDataProvider).value;
    if (prayerData != null) {
      WidgetService.updateWidget(prayerData);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    String s(key) => LocalizationService.getString(lang, key);
    final notificationSettings = ref.watch(notificationsProvider);
    final canPop = Navigator.canPop(context);
    final bottomPadding = canPop ? 24.0 : 120.0;

    final body = SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: bottomPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMasterToggle(context, ref, s, notificationSettings),
          const SizedBox(height: 32),
          _buildSectionHeader(s('language')),
          _buildLanguageSelector(ref),
          const SizedBox(height: 32),
          _buildSectionHeader(lang == 'Malayalam' ? 'അലാറം മുൻകൂട്ടി സെറ്റ് ചെയ്യുക' : 'Set Alarm Reminder Offset'),
          _buildOffsetSelector(ref, lang, s),
          const SizedBox(height: 32),
          _buildSectionHeader(s('notifications')),
          const SizedBox(height: 16),
          _buildAlarmCard(context, ref, s('subhi'), 'Subhi', Icons.wb_twilight, notificationSettings['Subhi'] ?? true),
          _buildAlarmCard(context, ref, s('dhuhr'), 'Dhuhr', Icons.wb_sunny, notificationSettings['Dhuhr'] ?? true),
          _buildAlarmCard(context, ref, s('asr'), 'Asr', Icons.cloud_queue, notificationSettings['Asr'] ?? true),
          _buildAlarmCard(context, ref, s('maghrib'), 'Maghrib', Icons.wb_twilight, notificationSettings['Maghrib'] ?? true),
          _buildAlarmCard(context, ref, s('isha'), 'Isha', Icons.dark_mode, notificationSettings['Isha'] ?? true),
          const SizedBox(height: 32),
          _buildSectionHeader(lang == 'Malayalam' ? 'വിഡ്ജറ്റ് ക്രമീകരണങ്ങൾ' : 'Widget Settings'),
          const SizedBox(height: 16),
          _buildWidgetSettingCard(context, ref, s),
          const SizedBox(height: 32),
          const NativeAdWidget(),
          const SizedBox(height: 32),
          _buildSectionHeader(s('about')),
          _buildAboutCard(),
        ],
      ),
    );

    if (canPop) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F2B1D),
        body: SafeArea(
          child: Column(
            children: [
              // Premium back button header
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFFE5B96F), size: 18),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      s('settings'),
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              Expanded(child: body),
            ],
          ),
        ),
      );
    }

    return Container(
      color: Colors.transparent,
      child: body,
    );
  }

  Widget _buildAboutCard() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          const Icon(Icons.code_rounded, color: Color(0xFFE5B96F), size: 32),
          const SizedBox(height: 16),
          const Text(
            'Developed by',
            style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Mohamed Vakif',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFE5B96F)),
          ),
          const SizedBox(height: 4),
          const Text(
            'vakifp@gmail.com',
            style: TextStyle(color: Colors.white38, fontSize: 13, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFE5B96F).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'Flutter & Mobile App Developer',
              style: TextStyle(color: Color(0xFFE5B96F), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
            ),
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, color: Colors.white10),
          const SizedBox(height: 16),
          Text(
            'Version 1.0.0',
            style: TextStyle(color: Colors.white30, fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
    );
  }

  Widget _buildLanguageSelector(WidgetRef ref) {
    final currentLang = ref.watch(languageProvider);
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          _buildLangButton(ref, 'Malayalam', currentLang == 'Malayalam'),
          _buildLangButton(ref, 'English', currentLang == 'English'),
        ],
      ),
    );
  }

  Widget _buildOffsetSelector(WidgetRef ref, String lang, Function s) {
    final currentOffset = ref.watch(alarmOffsetProvider);
    final offsets = [0, 5, 10, 15];
    
    String getLabel(int mins) {
      if (mins == 0) {
        return lang == 'Malayalam' ? 'കൃത്യം സമയം' : 'Exact Time';
      }
      return lang == 'Malayalam' ? '$mins മിനിറ്റ് മുൻപ്' : '$mins min before';
    }

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: offsets.map((mins) {
          final isActive = currentOffset == mins;
          return Expanded(
            child: InkWell(
              onTap: () => ref.read(alarmOffsetProvider.notifier).setOffset(mins),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
                decoration: BoxDecoration(
                  color: isActive ? const Color(0xFFE5B96F) : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  getLabel(mins),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isActive ? const Color(0xFF0F2B1D) : Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLangButton(WidgetRef ref, String label, bool isActive) {
    return Expanded(
      child: InkWell(
        onTap: () => _changeLanguage(ref, label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFFE5B96F) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isActive ? const Color(0xFF0F2B1D) : Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  void _showPermissionDialog(BuildContext context, WidgetRef ref, Function s) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0F2B1D),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        title: Row(
          children: [
            const Icon(Icons.notifications_active_rounded, color: Color(0xFFE5B96F), size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                s('notifications') ?? 'Notifications',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          ref.read(languageProvider) == 'Malayalam'
              ? 'നിസ്കാര സമയങ്ങൾ കൃത്യമായി ഓർമ്മിപ്പിക്കുന്നതിന് നോട്ടിഫിക്കേഷൻ പെർമിഷൻ നൽകേണ്ടതുണ്ട്. ദയവായി ക്രമീകരണങ്ങളിൽ അനുമതി നൽകുക.'
              : 'Notification permission is required to remind you of prayer times. Please grant permission in App Settings.',
          style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              s('cancel') ?? 'Cancel',
              style: const TextStyle(color: Colors.white60),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await openAppSettings();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE5B96F),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text(
              'Settings',
              style: TextStyle(color: Color(0xFF0F2B1D), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMasterToggle(BuildContext context, WidgetRef ref, Function s, Map<String, bool> settings) {
    final isAnyOn = settings.values.any((v) => v);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s('notifications'), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const Text('Master Toggle', style: TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
          Switch(
            value: isAnyOn,
            onChanged: (val) async {
              if (val) {
                final hasPermission = await NotificationService.checkAndRequestPermission();
                if (!hasPermission) {
                  if (context.mounted) {
                    _showPermissionDialog(context, ref, s);
                  }
                  return;
                }
              }
              ref.read(notificationsProvider.notifier).toggleAll(val);
            },
            activeThumbColor: const Color(0xFFE5B96F),
            activeTrackColor: const Color(0xFFE5B96F).withValues(alpha: 0.4),
          ),
        ],
      ),
    );
  }

  Widget _buildAlarmCard(BuildContext context, WidgetRef ref, String label, String key, IconData icon, bool isActive) {
    String s(k) => LocalizationService.getString(ref.read(languageProvider), k);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFE5B96F)),
          const SizedBox(width: 20),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white))),
          Switch(
            value: isActive,
            onChanged: (val) async {
              if (val) {
                final hasPermission = await NotificationService.checkAndRequestPermission();
                if (!hasPermission) {
                  if (context.mounted) {
                    _showPermissionDialog(context, ref, s);
                  }
                  return;
                }
              }
              ref.read(notificationsProvider.notifier).toggle(key);
            },
            activeThumbColor: const Color(0xFFE5B96F),
            activeTrackColor: const Color(0xFFE5B96F).withValues(alpha: 0.4),
          ),
        ],
      ),
    );
  }

  Widget _buildWidgetSettingCard(BuildContext context, WidgetRef ref, Function s) {
    final prayerData = ref.watch(prayerDataProvider).value;
    if (prayerData == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: ListTile(
        onTap: () async {
          await WidgetService.updateWidget(prayerData);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  ref.read(languageProvider) == 'Malayalam'
                      ? 'ഹോം സ്ക്രീൻ വിഡ്ജറ്റ് വിജയകരമായി അപ്‌ഡേറ്റ് ചെയ്തു'
                      : 'Home Screen Widget updated successfully',
                ),
                backgroundColor: const Color(0xFF0F2B1D),
              ),
            );
          }
        },
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFE5B96F).withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.widgets_rounded, color: Color(0xFFE5B96F)),
        ),
        title: Text(
          ref.read(languageProvider) == 'Malayalam' ? 'വിഡ്ജറ്റ് അപ്‌ഡേറ്റ് ചെയ്യുക' : 'Update Home Screen Widget',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
        ),
        subtitle: Text(
          ref.read(languageProvider) == 'Malayalam'
              ? 'ക്ലിക്ക് ചെയ്ത് ഹോം സ്ക്രീൻ വിഡ്ജറ്റ് അപ്‌ഡേറ്റ് ചെയ്യുക'
              : 'Click to update your Home Screen widget',
          style: const TextStyle(fontSize: 12, color: Colors.white54),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.white30),
      ),
    );
  }
}
