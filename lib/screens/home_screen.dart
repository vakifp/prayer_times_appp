import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import '../core/providers.dart';
import '../core/theme.dart';
import '../core/localization.dart';
import '../data/prayer_service.dart';
import '../data/notification_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'qibla_screen.dart';
import 'calendar_screen.dart';
import 'settings_screen.dart';
import 'widgets/native_ad_widget.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedNavIndex = 0;
  final PageController _pageController = PageController();

  void _onNavTap(int index) {
    setState(() => _selectedNavIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutQuart,
    );
  }

  void _showPermissionDialog(Function s) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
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
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              s('cancel') ?? 'Cancel',
              style: const TextStyle(color: Colors.white60),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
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

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    String s(key) => LocalizationService.getString(lang, key);
    final cityNameAsync = ref.watch(cityNameProvider);
    final cityName = cityNameAsync.value ?? "Kozhikode";

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0F2B1D), Color(0xFF07140E)],
          ),
        ),
        child: Stack(
          children: [
            Column(
              children: [
                // Persistent Unified Top Navigation Header
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                    child: _buildHeader(cityName, s),
                  ),
                ),
                
                // Screen contents
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (index) => setState(() => _selectedNavIndex = index),
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildContent(context, s),
                      const QiblaScreen(),
                      const CalendarScreen(),
                      const SettingsScreen(),
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              bottom: 30,
              left: 24,
              right: 24,
              child: _buildGlassBottomNav(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Function s) {
    final prayerDataAsync = ref.watch(prayerDataProvider);
    return prayerDataAsync.when(
      data: (data) => CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  _buildPremiumPrayerStatus(data, s),
                  const SizedBox(height: 16),
                  const NativeAdWidget(),
                  const SizedBox(height: 16),
                  _buildInspirationCard(),
                  const SizedBox(height: 140),
                ],
              ),
            ),
          ),
        ],
      ),
      loading: () => const Center(
        child: CircularProgressIndicator(color: Color(0xFFE5B96F)),
      ),
      error: (err, stack) => _buildErrorUI(s),
    );
  }

  Widget _buildErrorUI(Function s) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_off_rounded, size: 48, color: Colors.white30),
            const SizedBox(height: 24),
            Text(s('search_location'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _showLocationSearch(s),
              icon: const Icon(Icons.search),
              label: Text(s('search')),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE5B96F),
                foregroundColor: const Color(0xFF0F2B1D),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildHeader(String cityName, Function s) {
    final now = ref.watch(prayerTimerProvider).value ?? DateTime.now();
    final lang = ref.watch(languageProvider);
    
    final timeStr = DateFormat('hh:mm a').format(now);
    final dateStr = DateFormat('EEEE, MMM dd').format(now);
    
    // Dynamic color system
    const primaryColor = Colors.white;
    const secondaryColor = Colors.white60;
    const goldColor = Color(0xFFE5B96F);
    final iconBgColor = Colors.white.withValues(alpha: 0.08);
    final langBgColor = Colors.white.withValues(alpha: 0.12);
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Left side: Active Location & Search Button
        GestureDetector(
          onTap: () => _showLocationSearch(s),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconBgColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  color: goldColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lang == 'Malayalam' ? 'ലൊക്കേഷൻ' : 'Location',
                    style: TextStyle(
                      color: secondaryColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    cityName,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        
        // Right side: Ticking Time & Date
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    final newLang = lang == 'Malayalam' ? 'English' : 'Malayalam';
                    ref.read(languageProvider.notifier).state = newLang;
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: langBgColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      lang == 'Malayalam' ? 'ENG' : 'മല',
                      style: const TextStyle(color: primaryColor, fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  timeStr,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: goldColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              dateStr,
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPremiumPrayerStatus(PrayerData data, Function s) {
    final notificationSettings = ref.watch(notificationsProvider);
    final currentTime = ref.watch(prayerTimerProvider).value ?? DateTime.now();
    final lang = ref.watch(languageProvider);
    
    // Recalculate remaining time every second using the actual next prayer time
    final remaining = data.nextPrayerDateTime.difference(currentTime);
    final hours = remaining.inHours;
    final minutes = remaining.inMinutes % 60;
    final seconds = remaining.inSeconds % 60;
    
    final countdownStr = '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    final isAnyOn = notificationSettings.values.any((v) => v);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.white60, size: 12),
                      const SizedBox(width: 4),
                      Text(data.cityName, style: const TextStyle(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(data.nextPrayerName, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        data.nextPrayerTime, 
                        style: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(10)),
                        child: Text(
                          '$countdownStr remaining',
                          style: const TextStyle(color: Color(0xFFE5B96F), fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: const Icon(Icons.wb_sunny_rounded, color: Color(0xFFE5B96F), size: 32),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(color: Colors.white10),
          const SizedBox(height: 16),
          // Inline "Change All" master toggle row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                lang == 'Malayalam' ? 'അലാറം ഓർമ്മപ്പെടുത്തലുകൾ' : 'Prayer Notifications',
                style: const TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.bold),
              ),
              GestureDetector(
                onTap: () async {
                  if (!isAnyOn) {
                    final hasPermission = await NotificationService.checkAndRequestPermission();
                    if (!hasPermission) {
                      _showPermissionDialog(s);
                      return;
                    }
                  }
                  ref.read(notificationsProvider.notifier).toggleAll(!isAnyOn);
                  final status = !isAnyOn 
                    ? (lang == 'Malayalam' ? "വിജ്ഞാപനങ്ങൾ എല്ലാം ഓണാക്കി" : "All notifications enabled") 
                    : (lang == 'Malayalam' ? "വിജ്ഞാപനങ്ങൾ എല്ലാം ഓഫാക്കി" : "All notifications disabled");
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(status),
                      duration: const Duration(seconds: 1),
                      backgroundColor: AppColors.sereneGreen,
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isAnyOn ? Icons.notifications_active : Icons.notifications_off,
                        color: const Color(0xFFE5B96F),
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isAnyOn 
                          ? (lang == 'Malayalam' ? 'എല്ലാം ഓഫ്' : 'Disable All')
                          : (lang == 'Malayalam' ? 'എല്ലാം ഓൺ' : 'Enable All'),
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const SizedBox(height: 20),
          Column(
            children: [
              _buildModernTime(s('subhi'), data.subhi, 'Subhi', notificationSettings['Subhi'] ?? true, lang, data.nextPrayerName == s('subhi')),
              _buildModernTime(s('dhuhr'), data.dhuhr, 'Dhuhr', notificationSettings['Dhuhr'] ?? true, lang, data.nextPrayerName == s('dhuhr')),
              _buildModernTime(s('asr'), data.asr, 'Asr', notificationSettings['Asr'] ?? true, lang, data.nextPrayerName == s('asr')),
              _buildModernTime(s('maghrib'), data.maghrib, 'Maghrib', notificationSettings['Maghrib'] ?? true, lang, data.nextPrayerName == s('maghrib')),
              _buildModernTime(s('isha'), data.isha, 'Isha', notificationSettings['Isha'] ?? true, lang, data.nextPrayerName == s('isha')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModernTime(String label, String time, String key, bool isActive, String lang, bool isNextPrayer) {
    String s(k) => LocalizationService.getString(lang, k);
    IconData icon;
    switch (key) {
      case 'Subhi':
        icon = Icons.wb_twilight_rounded;
        break;
      case 'Dhuhr':
        icon = Icons.wb_sunny_rounded;
        break;
      case 'Asr':
        icon = Icons.cloud_queue_rounded;
        break;
      case 'Maghrib':
        icon = Icons.wb_twilight_rounded;
        break;
      case 'Isha':
        icon = Icons.dark_mode_rounded;
        break;
      default:
        icon = Icons.alarm;
    }

    return GestureDetector(
      onTap: () async {
        if (!isActive) {
          final hasPermission = await NotificationService.checkAndRequestPermission();
          if (!hasPermission) {
            _showPermissionDialog(s);
            return;
          }
        }
        ref.read(notificationsProvider.notifier).toggle(key);
        final status = !isActive 
          ? (lang == 'Malayalam' ? "വിജ്ഞാപനം ഓണാക്കി" : "Notification enabled") 
          : (lang == 'Malayalam' ? "വിജ്ഞാപനം ഓഫാക്കി" : "Notification disabled");
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$label: $status'),
            duration: const Duration(milliseconds: 600),
            backgroundColor: AppColors.sereneGreen,
          ),
        );
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isNextPrayer 
              ? const Color(0xFFE5B96F).withValues(alpha: 0.08)
              : Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isNextPrayer 
                ? const Color(0xFFE5B96F).withValues(alpha: 0.4)
                : Colors.white.withValues(alpha: 0.06),
            width: isNextPrayer ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isNextPrayer 
                    ? const Color(0xFFE5B96F).withValues(alpha: 0.15)
                    : Colors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon, 
                color: isNextPrayer ? const Color(0xFFE5B96F) : Colors.white70, 
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label, 
                    style: TextStyle(
                      color: isNextPrayer ? const Color(0xFFE5B96F) : Colors.white, 
                      fontSize: 16, 
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (isNextPrayer)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        lang == 'Malayalam' ? 'അടുത്ത നിസ്കാരം' : 'Next Prayer',
                        style: const TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                    ),
                ],
              ),
            ),
            Text(
              time, 
              style: TextStyle(
                color: isNextPrayer ? const Color(0xFFE5B96F) : Colors.white70, 
                fontSize: 16, 
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 16),
            Icon(
              isActive ? Icons.notifications_active_rounded : Icons.notifications_none_rounded, 
              color: isActive ? const Color(0xFFE5B96F) : Colors.white24, 
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInspirationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: const Column(
        children: [
          Icon(Icons.format_quote_rounded, color: Color(0xFFE5B96F), size: 40),
          SizedBox(height: 16),
          Text(
            'തീർച്ചയായും നിസ്കാരം വിശ്വാസികൾക്ക് നിശ്ചിത സമയങ്ങളിൽ നിർബന്ധമാക്കപ്പെട്ട ഒന്നാകുന്നു.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.6, color: Colors.white),
          ),
          SizedBox(height: 12),
          Text('സൂറത്തുൽ നിസാഅ്', style: TextStyle(color: Color(0xFFE5B96F), fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
        ],
      ),
    );
  }

  Widget _buildGlassBottomNav() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(35),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(35),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildGlassNavItem(Icons.grid_view_rounded, 0),
              _buildGlassNavItem(Icons.explore_rounded, 1),
              _buildGlassNavItem(Icons.calendar_month_rounded, 2),
              _buildGlassNavItem(Icons.settings_outlined, 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlassNavItem(IconData icon, int index) {
    final isSelected = _selectedNavIndex == index;
    return GestureDetector(
      onTap: () => _onNavTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE5B96F) : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isSelected ? const Color(0xFF0F2B1D) : Colors.white38,
          size: 28,
        ),
      ),
    );
  }

  void _showLocationSearch(Function s) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF0F2B1D),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        title: Text(
          s('search_location'),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: '${s('enter_place')} (eg: Malappuram)',
            hintStyle: const TextStyle(color: Colors.white38),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFE5B96F)),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(manualLocationProvider.notifier).state = null;
              ref.read(manualCityNameProvider.notifier).state = null;
              Navigator.pop(dialogContext);
            },
            child: const Text('Use GPS', style: TextStyle(color: Color(0xFFE5B96F), fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(s('cancel'), style: const TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            onPressed: () async {
              final city = controller.text.trim();
              if (city.isNotEmpty) {
                Navigator.pop(dialogContext);
                
                // Show loading indicator
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('അന്വേഷിക്കുന്നു: $city...', style: const TextStyle(color: Color(0xFF0F2B1D), fontWeight: FontWeight.bold)),
                    duration: const Duration(seconds: 1),
                    backgroundColor: const Color(0xFFE5B96F),
                  ),
                );

                final result = await GeocodingService.searchCity(city);
                
                if (result != null) {
                  ref.read(manualLocationProvider.notifier).state = Position(
                    latitude: result['lat'],
                    longitude: result['lon'],
                    timestamp: DateTime.now(),
                    accuracy: 0, altitude: 0, heading: 0, speed: 0, speedAccuracy: 0, altitudeAccuracy: 0, headingAccuracy: 0,
                  );
                  ref.read(manualCityNameProvider.notifier).state = result['name'];
                  
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('ലൊക്കേഷൻ അപ്‌ഡേറ്റ് ചെയ്തു: ${result['name']}'), 
                      backgroundColor: const Color(0xFFE5B96F),
                    ),
                  );
                } else {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('ലൊക്കേഷൻ കണ്ടെത്താനായില്ല'), backgroundColor: Colors.redAccent),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE5B96F),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(s('search'), style: const TextStyle(color: Color(0xFF0F2B1D), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
