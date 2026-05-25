import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/providers.dart';
import '../core/localization.dart';
import 'widgets/native_ad_widget.dart';

class IslamicEvent {
  final String englishName;
  final String malayalamName;
  final int hMonth;
  final int hDay;
  final IconData icon;
  final Color color;

  IslamicEvent({
    required this.englishName,
    required this.malayalamName,
    required this.hMonth,
    required this.hDay,
    required this.icon,
    required this.color,
  });
}

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  final String _searchQuery = '';
  final bool _showOnlyUpcoming = false;
  int _activeViewIndex = 0; // 0 for Full Monthly Grid, 1 for Holy Days List

  // Month navigation state for Monthly Grid view
  int _gridYear = DateTime.now().year;
  int _gridMonth = DateTime.now().month;

  final List<IslamicEvent> _islamicEvents = [
    IslamicEvent(
      englishName: 'Hijri New Year',
      malayalamName: 'ഹിജ്റ പുതുവർഷം',
      hMonth: 1,
      hDay: 1,
      icon: Icons.brightness_3_rounded,
      color: const Color(0xFFE5B96F),
    ),
    IslamicEvent(
      englishName: 'Ashura',
      malayalamName: 'ആശൂറാഅ് (മുഹറം 10)',
      hMonth: 1,
      hDay: 10,
      icon: Icons.nights_stay_rounded,
      color: Colors.blueAccent,
    ),
    IslamicEvent(
      englishName: 'Milad-un-Nabi',
      malayalamName: 'നബിദിനം (മീലാദുന്നബി)',
      hMonth: 3,
      hDay: 12,
      icon: Icons.star_rounded,
      color: Colors.teal,
    ),
    IslamicEvent(
      englishName: 'Ramadan Start',
      malayalamName: 'റമദാൻ ആരംഭം',
      hMonth: 9,
      hDay: 1,
      icon: Icons.nights_stay_outlined,
      color: Colors.indigoAccent,
    ),
    IslamicEvent(
      englishName: 'Laylat al-Qadr',
      malayalamName: 'ലൈലത്തുൽ ഖദ്ർ',
      hMonth: 9,
      hDay: 27,
      icon: Icons.flash_on_rounded,
      color: Colors.amber,
    ),
    IslamicEvent(
      englishName: 'Eid-al-Fitr (Cheriya Perunnal)',
      malayalamName: 'ഈദുൽ ഫിത്വർ (ചെറിയ പെരുന്നാൾ)',
      hMonth: 10,
      hDay: 1,
      icon: Icons.celebration_rounded,
      color: const Color(0xFFE5B96F),
    ),
    IslamicEvent(
      englishName: 'Hajj Start',
      malayalamName: 'ഹജ്ജ് കർമ്മങ്ങളുടെ ആരംഭം',
      hMonth: 12,
      hDay: 8,
      icon: Icons.roofing_rounded,
      color: Colors.deepOrange,
    ),
    IslamicEvent(
      englishName: 'Day of Arafah',
      malayalamName: 'അറഫാ ദിനം',
      hMonth: 12,
      hDay: 9,
      icon: Icons.filter_hdr_rounded,
      color: Colors.purple,
    ),
    IslamicEvent(
      englishName: 'Eid-al-Adha (Valiya Perunnal)',
      malayalamName: 'ഈദുൽ അദ്ഹാ (വലിയ പെരുന്നാൾ)',
      hMonth: 12,
      hDay: 10,
      icon: Icons.yard_rounded,
      color: Colors.green,
    ),
  ];

  String _getMalayalamHijriMonth(int month) {
    const months = {
      1: 'മുഹറം',
      2: 'സഫർ',
      3: 'റബീഉൽ അവ്വൽ',
      4: 'റബീഉൽ ആഖിർ',
      5: 'ജമാദുൽ അവ്വൽ',
      6: 'ജമാദുൽ ആഖിർ',
      7: 'റജബ്',
      8: 'ശഅ്ബാൻ',
      9: 'റമദാൻ',
      10: 'ശവ്വാൽ',
      11: 'ദുൽഖഅ്ദ്',
      12: 'ദുൽഹിജ്ജ'
    };
    return months[month] ?? '';
  }

  String _getEnglishHijriMonth(int month) {
    const months = {
      1: 'Muharram',
      2: 'Safar',
      3: 'Rabi\' al-Awwal',
      4: 'Rabi\' al-Thani',
      5: 'Jumada al-Awwal',
      6: 'Jumada al-Thani',
      7: 'Rajab',
      8: 'Sha\'ban',
      9: 'Ramadan',
      10: 'Shawwal',
      11: 'Dhu al-Qi\'dah',
      12: 'Dhu al-Hijjah'
    };
    return months[month] ?? '';
  }

  String _getMalayalamGregorianMonth(int month) {
    const months = {
      1: 'ജനുവരി',
      2: 'ഫെബ്രുവരി',
      3: 'മാർച്ച്',
      4: 'ഏപ്രിൽ',
      5: 'മേയ്',
      6: 'ജൂൺ',
      7: 'ജൂലൈ',
      8: 'ആഗസ്റ്റ്',
      9: 'സെപ്റ്റംബർ',
      10: 'ഒക്ടോബർ',
      11: 'നവംബർ',
      12: 'ഡിസംബർ'
    };
    return months[month] ?? '';
  }

  String _getMalayalamWeekday(int weekday) {
    const days = {
      1: 'തിങ്കളാഴ്ച',
      2: 'ചൊവ്വാഴ്ച',
      3: 'ബുധനാഴ്ച',
      4: 'വ്യാഴാഴ്ച',
      5: 'വെള്ളിയാഴ്ച',
      6: 'ശനിയാഴ്ച',
      7: 'ഞായറാഴ്ച'
    };
    return days[weekday] ?? '';
  }

  DateTime _getEventDate(IslamicEvent event, int currentHijriYear) {
    final hijriCal = HijriCalendar();
    return hijriCal.hijriToGregorian(currentHijriYear, event.hMonth, event.hDay);
  }

  DateTime _getNextEventDate(IslamicEvent event) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final currentHijriYear = HijriCalendar.now().hYear;

    final dateThisYear = _getEventDate(event, currentHijriYear);
    final dateCompare = DateTime(dateThisYear.year, dateThisYear.month, dateThisYear.day);

    if (dateCompare.isAfter(today) || dateCompare.isAtSameMomentAs(today)) {
      return dateThisYear;
    }

    return _getEventDate(event, currentHijriYear + 1);
  }

  int _getDaysInMonth(int year, int month) {
    if (month == 2) {
      final isLeap = (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
      return isLeap ? 29 : 28;
    }
    const days = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    return days[month - 1];
  }

  List<Widget> _buildCalendarDays(String lang, Function s) {
    final isMal = lang == 'Malayalam';
    final firstDayWeekday = DateTime(_gridYear, _gridMonth, 1).weekday; // 1 = Monday, 7 = Sunday
    final totalDays = _getDaysInMonth(_gridYear, _gridMonth);
    
    // Align so Sunday is at index 0
    final emptySpaces = firstDayWeekday == 7 ? 0 : firstDayWeekday;
    
    final List<Widget> dayWidgets = [];
    
    for (int i = 0; i < emptySpaces; i++) {
      dayWidgets.add(const SizedBox());
    }
    
    final today = DateTime.now();
    
    for (int day = 1; day <= totalDays; day++) {
      final date = DateTime(_gridYear, _gridMonth, day);
      final isToday = date.year == today.year && date.month == today.month && date.day == today.day;
      
      final hDate = HijriCalendar.fromDate(date);
      
      dayWidgets.add(
        GestureDetector(
          onTap: () {
            final hMonthName = isMal ? _getMalayalamHijriMonth(hDate.hMonth) : _getEnglishHijriMonth(hDate.hMonth);
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                backgroundColor: const Color(0xFF0F2B1D),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                title: Text(
                  isMal 
                      ? '${date.day} ${_getMalayalamGregorianMonth(date.month)} ${date.year}'
                      : DateFormat('dd MMMM yyyy').format(date),
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${s('hijri_date')}:',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${hDate.hDay} $hMonthName ${hDate.hYear} AH',
                      style: const TextStyle(color: Color(0xFFE5B96F), fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(s('ok'), style: const TextStyle(color: Color(0xFFE5B96F), fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isToday 
                  ? const Color(0xFFE5B96F) 
                  : Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isToday 
                    ? const Color(0xFFE5B96F) 
                    : Colors.white.withValues(alpha: 0.05),
                width: 1.5,
              ),
              boxShadow: isToday ? [
                BoxShadow(
                  color: const Color(0xFFE5B96F).withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ] : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$day',
                  style: TextStyle(
                    color: isToday ? Colors.black : Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${hDate.hDay}',
                  style: TextStyle(
                    color: isToday ? Colors.black54 : const Color(0xFFE5B96F),
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    
    return dayWidgets;
  }

  void _nextMonth() {
    setState(() {
      if (_gridMonth == 12) {
        _gridMonth = 1;
        _gridYear++;
      } else {
        _gridMonth++;
      }
    });
  }

  void _prevMonth() {
    setState(() {
      if (_gridMonth == 1) {
        _gridMonth = 12;
        _gridYear--;
      } else {
        _gridMonth--;
      }
    });
  }

  Widget _buildSlidingTabs(bool isMal, Function s) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _activeViewIndex = 0),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _activeViewIndex == 0 ? const Color(0xFFE5B96F) : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    s('calendar_grid'),
                    style: TextStyle(
                      color: _activeViewIndex == 0 ? Colors.black : Colors.white60,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _activeViewIndex = 1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _activeViewIndex == 1 ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    s('holy_days'),
                    style: TextStyle(
                      color: _activeViewIndex == 1 ? Colors.black : Colors.white60,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarGridView(bool isMal, Function s) {
    final monthName = isMal 
        ? '${_getMalayalamGregorianMonth(_gridMonth)} $_gridYear'
        : DateFormat('MMMM yyyy').format(DateTime(_gridYear, _gridMonth));
        
    final weekdays = isMal 
        ? ['ഞാ', 'തി', 'ചൊ', 'ബു', 'വ്യാ', 'വെ', 'ശ']
        : ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Column(
          children: [
            // Calendar Month Navigation Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: _prevMonth,
                  icon: const Icon(Icons.chevron_left_rounded, color: Color(0xFFE5B96F), size: 28),
                ),
                Text(
                  monthName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: _nextMonth,
                  icon: const Icon(Icons.chevron_right_rounded, color: Color(0xFFE5B96F), size: 28),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(color: Colors.white10, height: 1),
            const SizedBox(height: 16),
            
            // Weekdays Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: weekdays.map((day) => Expanded(
                child: Center(
                  child: Text(
                    day,
                    style: const TextStyle(
                      color: Color(0xFFE5B96F),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              )).toList(),
            ),
            const SizedBox(height: 12),
            
            // Days Grid
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: _buildCalendarDays(isMal ? 'Malayalam' : 'English', s),
            ),
            
            const SizedBox(height: 20),
            // Calendar Legend Row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.white30, shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Text(s('gregorian'), style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold)),
                const SizedBox(width: 20),
                Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFFE5B96F), shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Text(s('hijri_date'), style: const TextStyle(color: Color(0xFFE5B96F), fontSize: 10, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05);
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final isMal = lang == 'Malayalam';
    String s(String key) => LocalizationService.getString(lang, key);
    final canPop = Navigator.canPop(context);
    final bottomPadding = canPop ? 24.0 : 110.0;
    
    final hDate = HijriCalendar.now();
    final hijriMonthName = isMal ? _getMalayalamHijriMonth(hDate.hMonth) : _getEnglishHijriMonth(hDate.hMonth);
    final hijriDateStr = '${hDate.hDay} $hijriMonthName ${hDate.hYear} AH';
    
    final gregDateStr = isMal 
        ? '${_getMalayalamWeekday(DateTime.now().weekday)}, ${DateTime.now().day} ${_getMalayalamGregorianMonth(DateTime.now().month)} ${DateTime.now().year}'
        : DateFormat('EEEE, dd MMMM yyyy').format(DateTime.now());

    // Filter events for the Holy Days tab
    final filteredEvents = _islamicEvents.where((event) {
      final name = isMal ? event.malayalamName : event.englishName;
      final matchesSearch = name.toLowerCase().contains(_searchQuery.toLowerCase());
      
      if (!matchesSearch) return false;
      
      if (_showOnlyUpcoming) {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final eventDate = _getNextEventDate(event);
        final eventCompare = DateTime(eventDate.year, eventDate.month, eventDate.day);
        return eventCompare.isAfter(today);
      }
      
      return true;
    }).toList();

    // Sort events
    filteredEvents.sort((a, b) {
      final dateA = _getNextEventDate(a);
      final dateB = _getNextEventDate(b);
      return dateA.compareTo(dateB);
    });

    final contentColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Today's Hijri Date Header Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5B96F).withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.nights_stay_rounded,
                          color: Color(0xFFE5B96F),
                          size: 28,
                        ),
                      ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s('todays_hijri_date'),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.5),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              hijriDateStr,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              gregDateStr,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.3),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.1),

              // Segmented sliding view selection tabs
              _buildSlidingTabs(isMal, s),
              const SizedBox(height: 12),

              // Dynamic Tab View
              Expanded(
                child: _activeViewIndex == 0
                    ? SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.only(bottom: bottomPadding),
                        child: Column(
                          children: [
                            _buildCalendarGridView(isMal, s),
                            const SizedBox(height: 24),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24),
                              child: NativeAdWidget(),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          // Events List View
                          Expanded(
                            child: filteredEvents.isEmpty
                                ? Center(
                                    child: Text(
                                      s('no_events_found'),
                                      style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 16),
                                    ),
                                  )
                                : ListView.builder(
                                    physics: const BouncingScrollPhysics(),
                                    padding: EdgeInsets.fromLTRB(24, 8, 24, bottomPadding),
                                    itemCount: filteredEvents.length,
                                    itemBuilder: (context, index) {
                                      final event = filteredEvents[index];
                                      final nextDate = _getNextEventDate(event);
                                      final now = DateTime.now();
                                      final today = DateTime(now.year, now.month, now.day);
                                      final targetDay = DateTime(nextDate.year, nextDate.month, nextDate.day);
                                      
                                      final daysLeft = targetDay.difference(today).inDays;
                                      
                                      String countdownText = '';
                                      if (daysLeft == 0) {
                                        countdownText = isMal ? 'ഇന്ന്' : 'Today';
                                      } else if (daysLeft == 1) {
                                        countdownText = isMal ? 'നാളെ' : 'Tomorrow';
                                      } else {
                                        countdownText = isMal ? '$daysLeft ദിവസങ്ങൾക്ക് ശേഷം' : 'In $daysLeft days';
                                      }

                                      final eventMonthStr = isMal ? _getMalayalamHijriMonth(event.hMonth) : _getEnglishHijriMonth(event.hMonth);
                                      final hijriCalendarStr = '${event.hDay} $eventMonthStr';
                                      
                                      final formattedGregDate = isMal
                                          ? '${nextDate.day} ${_getMalayalamGregorianMonth(nextDate.month)} ${nextDate.year}'
                                          : DateFormat('dd MMM yyyy').format(nextDate);

                                      return Container(
                                        margin: const EdgeInsets.only(bottom: 14),
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.04),
                                          borderRadius: BorderRadius.circular(24),
                                          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                                        ),
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            // Event Icon
                                            Container(
                                              padding: const EdgeInsets.all(12),
                                              decoration: BoxDecoration(
                                                color: event.color.withValues(alpha: 0.12),
                                                borderRadius: BorderRadius.circular(18),
                                              ),
                                              child: Icon(
                                                event.icon,
                                                color: event.color,
                                                size: 24,
                                              ),
                                            ),
                                            const SizedBox(width: 16),
                                            
                                            // Name & Date Details
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    isMal ? event.malayalamName : event.englishName,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 15,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  
                                                  // Secure Vertical Dates Column to prevent horizontal overflows
                                                  Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          const Icon(Icons.nights_stay_outlined, color: Color(0xFFE5B96F), size: 12),
                                                          const SizedBox(width: 6),
                                                          Expanded(
                                                            child: Text(
                                                              hijriCalendarStr,
                                                              style: const TextStyle(
                                                                color: Color(0xFFE5B96F),
                                                                fontSize: 11,
                                                                fontWeight: FontWeight.w600,
                                                              ),
                                                              maxLines: 1,
                                                              overflow: TextOverflow.ellipsis,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 6),
                                                      Row(
                                                        children: [
                                                          const Icon(Icons.calendar_month_outlined, color: Colors.white30, size: 12),
                                                          const SizedBox(width: 6),
                                                          Expanded(
                                                            child: Text(
                                                              formattedGregDate,
                                                              style: const TextStyle(
                                                                color: Colors.white38,
                                                                fontSize: 11,
                                                                fontWeight: FontWeight.w600,
                                                              ),
                                                              maxLines: 1,
                                                              overflow: TextOverflow.ellipsis,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 10),
                                                  
                                                  // Countdown Badge (rendered below to avoid any horizontal squeezes/overlaps)
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                    decoration: BoxDecoration(
                                                      color: daysLeft <= 30
                                                          ? const Color(0xFFE5B96F).withValues(alpha: 0.15)
                                                          : Colors.white.withValues(alpha: 0.04),
                                                      borderRadius: BorderRadius.circular(10),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                          Icons.timer_outlined,
                                                          color: daysLeft <= 30 ? const Color(0xFFE5B96F) : Colors.white60,
                                                          size: 10,
                                                        ),
                                                        const SizedBox(width: 4),
                                                        Text(
                                                          countdownText,
                                                          style: TextStyle(
                                                            color: daysLeft <= 30 ? const Color(0xFFE5B96F) : Colors.white70,
                                                            fontSize: 10,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ).animate().fadeIn(delay: (50 * index).ms).slideX(begin: 0.05);
                                    },
                                  ),
                          ),
                        ],
                      ),
              ),
            ],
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
                      s('islamic_calendar'),
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              Expanded(child: contentColumn),
            ],
          ),
        ),
      );
    }

    return contentColumn;
  }
}
