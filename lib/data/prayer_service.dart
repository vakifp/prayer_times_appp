import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';

class GeocodingService {
  static Future<Map<String, dynamic>?> searchCity(String city) async {
    try {
      final url = Uri.parse('https://nominatim.openstreetmap.org/search?q=$city&format=json&limit=1');
      final response = await http.get(url, headers: {'User-Agent': 'PrayerTimesApp/1.0'});
      
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        if (data.isNotEmpty) {
          return {
            'lat': double.parse(data[0]['lat']),
            'lon': double.parse(data[0]['lon']),
            'name': data[0]['display_name'].split(',').first,
          };
        }
      }
    } catch (e) {
      debugPrint('Geocoding error: $e');
    }
    return null;
  }
}

class PrayerData {
  final String subhi;
  final String dhuhr;
  final String asr;
  final String maghrib;
  final String isha;
  final DateTime subhiDateTime;
  final DateTime dhuhrDateTime;
  final DateTime asrDateTime;
  final DateTime maghribDateTime;
  final DateTime ishaDateTime;
  final String nextPrayerName;
  final String nextPrayerTime;
  final Duration timeUntilNext;
  final DateTime nextPrayerDateTime;
  final String cityName;

  PrayerData({
    required this.subhi,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.subhiDateTime,
    required this.dhuhrDateTime,
    required this.asrDateTime,
    required this.maghribDateTime,
    required this.ishaDateTime,
    required this.nextPrayerName,
    required this.nextPrayerTime,
    required this.timeUntilNext,
    required this.nextPrayerDateTime,
    required this.cityName,
  });
}

class PrayerService {
  static Future<PrayerData> getPrayerTimes(Position position, String cityName, String lang) async {
    final coordinates = Coordinates(position.latitude, position.longitude);
    final params = CalculationMethod.muslim_world_league.getParameters();
    params.madhab = Madhab.shafi;
    
    final prayerTimes = PrayerTimes.today(coordinates, params);
    final formatter = DateFormat.jm();
    
    Prayer nextPrayer = prayerTimes.nextPrayer();
    DateTime? nextPrayerDateTime;
    String nextPrayerName = "";

    if (nextPrayer == Prayer.none) {
      // All prayers for today are done, get tomorrow's Fajr
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final tomorrowTimes = PrayerTimes(
        coordinates,
        DateComponents.from(tomorrow),
        params,
      );
      nextPrayer = Prayer.fajr;
      nextPrayerDateTime = tomorrowTimes.fajr;
      nextPrayerName = lang == 'Malayalam' ? "സുബ്ഹി" : "Subhi";
    } else {
      nextPrayerDateTime = prayerTimes.timeForPrayer(nextPrayer);
      nextPrayerName = lang == 'Malayalam' 
          ? _getMalayalamName(nextPrayer) 
          : _getEnglishNameFromPrayer(nextPrayer);
    }

    final nextPrayerTime = nextPrayerDateTime != null 
        ? formatter.format(nextPrayerDateTime) 
        : "";
    
    final timeUntilNext = nextPrayerDateTime != null 
        ? nextPrayerDateTime.difference(DateTime.now())
        : Duration.zero;

    return PrayerData(
      subhi: formatter.format(prayerTimes.fajr),
      dhuhr: formatter.format(prayerTimes.dhuhr),
      asr: formatter.format(prayerTimes.asr),
      maghrib: formatter.format(prayerTimes.maghrib),
      isha: formatter.format(prayerTimes.isha),
      subhiDateTime: prayerTimes.fajr,
      dhuhrDateTime: prayerTimes.dhuhr,
      asrDateTime: prayerTimes.asr,
      maghribDateTime: prayerTimes.maghrib,
      ishaDateTime: prayerTimes.isha,
      nextPrayerName: nextPrayerName,
      nextPrayerTime: nextPrayerTime,
      timeUntilNext: timeUntilNext,
      nextPrayerDateTime: nextPrayerDateTime ?? DateTime.now(),
      cityName: cityName,
    );
  }

  static String _getMalayalamName(Prayer prayer) {
    switch (prayer) {
      case Prayer.fajr:
        return "സുബ്ഹി";
      case Prayer.dhuhr:
        return DateTime.now().weekday == DateTime.friday ? "ജുമുഅ" : "ളുഹർ";
      case Prayer.asr:
        return "അസർ";
      case Prayer.maghrib:
        return "മഗ്‌രിബ്";
      case Prayer.isha:
        return "ഇശാ";
      default:
        return "അടുത്ത നിസ്കാരം";
    }
  }

  static String _getEnglishNameFromPrayer(Prayer prayer) {
    switch (prayer) {
      case Prayer.fajr:
        return "Subhi";
      case Prayer.dhuhr:
        return DateTime.now().weekday == DateTime.friday ? "Jumma" : "Dhuhr";
      case Prayer.asr:
        return "Asr";
      case Prayer.maghrib:
        return "Maghrib";
      case Prayer.isha:
        return "Isha";
      default:
        return "Prayer";
    }
  }

  static String getEnglishName(String malayalamName) {
    switch (malayalamName) {
      case "സുബ്ഹി":
        return "Fajr";
      case "ളുഹർ":
        return "Dhuhr";
      case "അസർ":
        return "Asr";
      case "മഗ്‌രിബ്":
        return "Maghrib";
      case "ഇശാ":
        return "Isha";
      default:
        return "Prayer";
    }
  }
}
