import 'package:home_widget/home_widget.dart';
import '../data/prayer_service.dart';

class WidgetService {
  static const String _groupId = 'group.prayer_times';
  static const String _androidWidgetName = 'PrayerWidgetProvider';

  static Future<void> updateWidget(PrayerData data) async {
    try {
      await HomeWidget.setAppGroupId(_groupId);
      
      await HomeWidget.saveWidgetData<String>('next_prayer_name', data.nextPrayerName);
      await HomeWidget.saveWidgetData<String>('next_prayer_time', data.nextPrayerTime);
      await HomeWidget.saveWidgetData<String>('city_name', data.cityName);
      
      // Save all times for a complete list widget
      await HomeWidget.saveWidgetData<String>('subhi', data.subhi);
      await HomeWidget.saveWidgetData<String>('dhuhr', data.dhuhr);
      await HomeWidget.saveWidgetData<String>('asr', data.asr);
      await HomeWidget.saveWidgetData<String>('maghrib', data.maghrib);
      await HomeWidget.saveWidgetData<String>('isha', data.isha);
      
      await HomeWidget.updateWidget(
        name: _androidWidgetName,
        androidName: _androidWidgetName,
      );
    } catch (e) {
      // Widget not supported or configured yet
    }
  }
}
