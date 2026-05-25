import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/prayer_service.dart';
import '../data/widget_service.dart';
import '../data/notification_service.dart';
import 'package:flutter/foundation.dart';

// Synchronous SharedPreferences provider populated at app startup
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden in main()');
});

final manualLocationProvider = StateProvider<Position?>((ref) => null);
final manualCityNameProvider = StateProvider<String?>((ref) => null);
final languageProvider = StateProvider<String>((ref) => 'Malayalam');

final alarmOffsetProvider = StateNotifierProvider<AlarmOffsetNotifier, int>((ref) {
  return AlarmOffsetNotifier(ref);
});

class AlarmOffsetNotifier extends StateNotifier<int> {
  final Ref ref;

  AlarmOffsetNotifier(this.ref) : super(0) {
    _load();
  }

  void _load() {
    final prefs = ref.read(sharedPreferencesProvider);
    state = prefs.getInt('alarm_offset_minutes') ?? 0;
  }

  Future<void> setOffset(int minutes) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt('alarm_offset_minutes', minutes);
    state = minutes;

    // Reschedule notifications using the latest offset and settings
    final prayerData = ref.read(prayerDataProvider).value;
    final position = ref.read(locationProvider).value ?? Position(longitude: 75.7804, latitude: 11.2588, timestamp: DateTime.now(), accuracy: 0, altitude: 0, heading: 0, speed: 0, speedAccuracy: 0, altitudeAccuracy: 0, headingAccuracy: 0);
    final settings = ref.read(notificationsProvider);
    if (prayerData != null) {
      NotificationService.schedulePrayerNotifications(prayerData, position, settings, minutes);
    }
  }
}

final notificationsProvider = StateNotifierProvider<NotificationSettingsNotifier, Map<String, bool>>((ref) {
  return NotificationSettingsNotifier(ref);
});

class NotificationSettingsNotifier extends StateNotifier<Map<String, bool>> {
  final Ref ref;

  NotificationSettingsNotifier(this.ref) : super({
    'Subhi': true,
    'Dhuhr': true,
    'Asr': true,
    'Maghrib': true,
    'Isha': true,
  }) {
    _load();
  }

  void _load() {
    final prefs = ref.read(sharedPreferencesProvider);
    state = {
      'Subhi': prefs.getBool('Subhi') ?? true,
      'Dhuhr': prefs.getBool('Dhuhr') ?? true,
      'Asr': prefs.getBool('Asr') ?? true,
      'Maghrib': prefs.getBool('Maghrib') ?? true,
      'Isha': prefs.getBool('Isha') ?? true,
    };
  }

  Future<void> toggle(String prayer) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final newValue = !(state[prayer] ?? true);
    await prefs.setBool(prayer, newValue);
    state = {...state, prayer: newValue};

    // Reschedule notifications using the latest state
    final prayerData = ref.read(prayerDataProvider).value;
    final position = ref.read(locationProvider).value ?? Position(longitude: 75.7804, latitude: 11.2588, timestamp: DateTime.now(), accuracy: 0, altitude: 0, heading: 0, speed: 0, speedAccuracy: 0, altitudeAccuracy: 0, headingAccuracy: 0);
    final offset = ref.read(alarmOffsetProvider);
    if (prayerData != null) {
      NotificationService.schedulePrayerNotifications(prayerData, position, state, offset);
    }
  }

  Future<void> toggleAll(bool value) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final newState = <String, bool>{};
    for (final key in state.keys) {
      await prefs.setBool(key, value);
      newState[key] = value;
    }
    state = newState;

    // Reschedule notifications using the latest state
    final prayerData = ref.read(prayerDataProvider).value;
    final position = ref.read(locationProvider).value ?? Position(longitude: 75.7804, latitude: 11.2588, timestamp: DateTime.now(), accuracy: 0, altitude: 0, heading: 0, speed: 0, speedAccuracy: 0, altitudeAccuracy: 0, headingAccuracy: 0);
    final offset = ref.read(alarmOffsetProvider);
    if (prayerData != null) {
      NotificationService.schedulePrayerNotifications(prayerData, position, state, offset);
    }
  }
}

// Background location updating helper
void _updateLocationInBackground(Ref ref) async {
  try {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission != LocationPermission.always && permission != LocationPermission.whileInUse) {
      return;
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      ),
    );

    // Save to cache
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setDouble('cached_latitude', position.latitude);
    await prefs.setDouble('cached_longitude', position.longitude);

    // Update state only if we don't have a manual search active
    final manualCity = ref.read(manualCityNameProvider);
    if (manualCity == null) {
      ref.read(manualLocationProvider.notifier).state = position;
    }
  } catch (e) {
    debugPrint("Background fetch error: $e");
  }
}

final locationProvider = FutureProvider<Position>((ref) async {
  final manualPos = ref.watch(manualLocationProvider);
  if (manualPos != null) return manualPos;

  try {
    // 1. Try to read from SharedPreferences cache first for instant loading
    final prefs = ref.watch(sharedPreferencesProvider);
    final cachedLat = prefs.getDouble('cached_latitude');
    final cachedLon = prefs.getDouble('cached_longitude');

    if (cachedLat != null && cachedLon != null) {
      // Trigger background update asynchronously
      _updateLocationInBackground(ref);
      return Position(
        latitude: cachedLat,
        longitude: cachedLon,
        timestamp: DateTime.now(),
        accuracy: 0, altitude: 0, heading: 0, speed: 0, speedAccuracy: 0, altitudeAccuracy: 0, headingAccuracy: 0,
      );
    }

    // 2. Try to get last known position (instant lookup, no satellite lock required)
    final lastKnown = await Geolocator.getLastKnownPosition();
    if (lastKnown != null) {
      _updateLocationInBackground(ref);
      return lastKnown;
    }

    // 3. Fallback to quick location check
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Position(longitude: 75.7804, latitude: 11.2588, timestamp: DateTime.now(), accuracy: 0, altitude: 0, heading: 0, speed: 0, speedAccuracy: 0, altitudeAccuracy: 0, headingAccuracy: 0);
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 3),
        ),
      );
      
      await prefs.setDouble('cached_latitude', position.latitude);
      await prefs.setDouble('cached_longitude', position.longitude);
      return position;
    }
    
    // Default to Kozhikode if no permission or services
    return Position(longitude: 75.7804, latitude: 11.2588, timestamp: DateTime.now(), accuracy: 0, altitude: 0, heading: 0, speed: 0, speedAccuracy: 0, altitudeAccuracy: 0, headingAccuracy: 0);
  } catch (e) {
    return Position(longitude: 75.7804, latitude: 11.2588, timestamp: DateTime.now(), accuracy: 0, altitude: 0, heading: 0, speed: 0, speedAccuracy: 0, altitudeAccuracy: 0, headingAccuracy: 0);
  }
});

final cityNameProvider = FutureProvider<String>((ref) async {
  final manualCity = ref.watch(manualCityNameProvider);
  if (manualCity != null) return manualCity;

  try {
    const isWeb = bool.fromEnvironment('dart.library.js_util');
    if (isWeb) return "Kozhikode";

    final position = await ref.watch(locationProvider.future);
    
    // Check SharedPreferences cache first
    final prefs = ref.watch(sharedPreferencesProvider);
    final cachedCity = prefs.getString('cached_city_name');
    final cachedLat = prefs.getDouble('cached_city_lat');
    final cachedLon = prefs.getDouble('cached_city_lon');
    
    if (cachedCity != null && cachedLat != null && cachedLon != null) {
      final distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        cachedLat,
        cachedLon,
      );
      if (distance < 10000) { // Within 10 km, reuse cache instantly
        return cachedCity;
      }
    }

    // Try reverse geocoding with a short 3-second timeout to prevent stalling
    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    ).timeout(const Duration(seconds: 3));

    if (placemarks.isNotEmpty) {
      final city = placemarks.first.locality ?? "Kozhikode";
      
      // Update cache
      await prefs.setString('cached_city_name', city);
      await prefs.setDouble('cached_city_lat', position.latitude);
      await prefs.setDouble('cached_city_lon', position.longitude);
      
      return city;
    }
    return cachedCity ?? "Kozhikode";
  } catch (e) {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs.getString('cached_city_name') ?? "Kozhikode";
  }
});

final prayerDataProvider = FutureProvider<PrayerData>((ref) async {
  final position = await ref.watch(locationProvider.future);
  final cityName = await ref.watch(cityNameProvider.future);
  final lang = ref.watch(languageProvider);
  
  final data = await PrayerService.getPrayerTimes(position, cityName, lang);
  
  // Update the Home Screen Widget whenever new data is fetched
  WidgetService.updateWidget(data);
  
  // Schedule Local Notifications
  final settings = ref.read(notificationsProvider);
  final offset = ref.read(alarmOffsetProvider);
  NotificationService.schedulePrayerNotifications(data, position, settings, offset);
  
  return data;
});

final prayerTimerProvider = StreamProvider<DateTime>((ref) {
  return Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now());
});
