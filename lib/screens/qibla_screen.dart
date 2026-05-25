import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:flutter_animate/flutter_animate.dart';

import '../core/providers.dart';
import '../core/localization.dart';
import 'widgets/native_ad_widget.dart';

class QiblaScreen extends ConsumerStatefulWidget {
  const QiblaScreen({super.key});

  @override
  ConsumerState<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends ConsumerState<QiblaScreen> {
  bool _isLoading = true;
  bool? _isSensorSupported;
  bool _isLocationEnabled = false;
  bool _isPermissionGranted = false;
  
  // Timer to fall back to calculated Qibla if the stream hangs
  Timer? _streamTimeoutTimer;
  bool _streamTimedOut = false;

  @override
  void initState() {
    super.initState();
    _checkHardwareAndPermissions();
  }

  @override
  void dispose() {
    _streamTimeoutTimer?.cancel();
    super.dispose();
  }

  Future<void> _checkHardwareAndPermissions() async {
    setState(() {
      _isLoading = true;
      _streamTimedOut = false;
    });

    try {
      // 1. Check compass sensor support
      final isSupported = await FlutterQiblah.androidDeviceSensorSupport();
      
      // 2. Check location service enabled
      final isLocationEnabled = await Geolocator.isLocationServiceEnabled();
      
      // 3. Check location permissions
      final permission = await Geolocator.checkPermission();
      final isPermissionGranted = permission == LocationPermission.always || 
                                  permission == LocationPermission.whileInUse;

      setState(() {
        _isSensorSupported = isSupported;
        _isLocationEnabled = isLocationEnabled;
        _isPermissionGranted = isPermissionGranted;
        _isLoading = false;
      });

      // If everything is good, start a 4-second timeout timer in case the stream hangs
      if (isSupported == true && isLocationEnabled && isPermissionGranted) {
        _streamTimeoutTimer?.cancel();
        _streamTimeoutTimer = Timer(const Duration(seconds: 4), () {
          if (mounted && _streamTimedOut == false) {
            setState(() {
              _streamTimedOut = true;
            });
          }
        });
      }
    } catch (e) {
      setState(() {
        _isSensorSupported = false;
        _isLoading = false;
      });
    }
  }

  Future<void> _requestPermission() async {
    try {
      final permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
        setState(() {
          _isPermissionGranted = true;
        });
        _checkHardwareAndPermissions();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('ലൊക്കേഷൻ അനുമതി നിഷേധിച്ചു'), backgroundColor: Colors.redAccent),
          );
        }
      }
    } catch (e) {
      debugPrint("Qibla error: $e");
    }
  }

  double _calculateQiblaAngle(double lat, double lon) {
    final double lat1 = lat * pi / 180.0;
    final double lon1 = lon * pi / 180.0;
    
    // Kaaba coordinates
    const double lat2 = 21.4225 * pi / 180.0;
    const double lon2 = 39.8262 * pi / 180.0;
    
    final double dLon = lon2 - lon1;
    
    final double y = sin(dLon);
    final double x = cos(lat1) * tan(lat2) - sin(lat1) * cos(dLon);
    
    double qibla = atan2(y, x) * 180.0 / pi;
    qibla = (qibla + 360.0) % 360.0;
    
    return qibla;
  }

  Future<void> _launchQiblaMap(double lat, double lon) async {
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&origin=$lat,$lon&destination=21.4225,39.8262&travelmode=walking'
    );
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('ഗൂഗിൾ മാപ്പ് തുറക്കാനായില്ല'), backgroundColor: Colors.redAccent),
          );
        }
      }
    } catch (e) {
      debugPrint("Map launch failed: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final isMal = lang == 'Malayalam';
    String s(String key) => LocalizationService.getString(lang, key);
    final canPop = Navigator.canPop(context);

    Widget body;
    if (_isLoading) {
      body = _buildLoadingView(isMal);
    } else if (!_isPermissionGranted) {
      body = _buildPermissionRequestView(isMal);
    } else if (!_isLocationEnabled) {
      body = _buildLocationServicesDisabledView(isMal);
    } else if (_isSensorSupported == false || _streamTimedOut) {
      body = _buildManualQiblaView(isMal);
    } else {
      body = _buildCompassStreamView(isMal, s);
    }

    // Pushed Standalone Page Wrap
    if (canPop) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F2B1D),
        body: SafeArea(
          child: Column(
            children: [
              // Premium unified dark header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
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
                      s('qibla'),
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

  Widget _buildLoadingView(bool isMal) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFE5B96F).withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.explore_outlined, size: 80, color: Color(0xFFE5B96F)),
          ).animate(onPlay: (controller) => controller.repeat())
           .scale(duration: 1.seconds, curve: Curves.easeInOut)
           .then()
           .scale(duration: 1.seconds, curve: Curves.easeInOut),
          const SizedBox(height: 24),
          Text(
            isMal ? 'ഖിബ്ല ലോഡ് ചെയ്യുന്നു...' : 'Initializing Qibla finder...',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionRequestView(bool isMal) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.redAccent.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.location_off_rounded, size: 64, color: Colors.redAccent),
            ),
            const SizedBox(height: 24),
            Text(
              isMal ? 'ലൊക്കേഷൻ അനുമതി ആവശ്യമാണ്' : 'Location Permission Required',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 12),
            Text(
              isMal 
                  ? 'കൃത്യമായ ഖിബ്ല ദിശ കണക്കാക്കാൻ ദയവായി ലൊക്കേഷൻ അനുമതി നൽകുക.'
                  : 'Please grant location permission to calculate the accurate Qibla direction.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white60, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _requestPermission,
              icon: const Icon(Icons.check_circle_rounded),
              label: Text(isMal ? 'അനുമതി നൽകുക' : 'Grant Access'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE5B96F),
                foregroundColor: const Color(0xFF0F2B1D),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationServicesDisabledView(bool isMal) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.orangeAccent.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.gps_off_rounded, size: 64, color: Colors.orangeAccent),
            ),
            const SizedBox(height: 24),
            Text(
              isMal ? 'ജി.പി.എസ് ഓഫ് ആണ്' : 'GPS Location is Disabled',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 12),
            Text(
              isMal 
                  ? 'ഖിബ്ല കണ്ടെത്താൻ ദയവായി നിങ്ങളുടെ ലൊക്കേഷൻ സേവനങ്ങൾ ഓൺ ചെയ്യുക.'
                  : 'Please enable GPS location services on your device to calculate Qibla direction.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white60, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () async {
                await Geolocator.openLocationSettings();
                _checkHardwareAndPermissions();
              },
              icon: const Icon(Icons.settings_outlined),
              label: Text(isMal ? 'ലൊക്കേഷൻ സർവീസ് തുറക്കുക' : 'Enable Location'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE5B96F),
                foregroundColor: const Color(0xFF0F2B1D),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                elevation: 0,
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: _checkHardwareAndPermissions,
              child: Text(isMal ? 'വീണ്ടും ശ്രമിക്കുക' : 'Try Again', style: const TextStyle(color: Color(0xFFE5B96F), fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManualQiblaView(bool isMal) {
    final locationAsync = ref.watch(locationProvider);
    
    return locationAsync.when(
      data: (position) {
        final qiblaAngle = _calculateQiblaAngle(position.latitude, position.longitude);
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.orangeAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.info_outline_rounded, color: Colors.orange, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      isMal ? 'മാനുവൽ മോഡ് (സെൻസർ പിന്തുണയില്ല)' : 'Manual Mode (Sensor unsupported)',
                      style: const TextStyle(color: Colors.orange, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                "${qiblaAngle.toInt()}°",
                style: const TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: -2,
                ),
              ),
              Text(
                isMal ? "വടക്ക് ദിശയിൽ നിന്നും (Clockwise)" : "from North (Clockwise)",
                style: const TextStyle(color: Colors.white54, fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 32),
              
              // Decorative Circular Manual Compass
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 260,
                    height: 260,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.04), width: 14),
                    ),
                  ),
                  Container(
                    width: 230,
                    height: 230,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.04),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Static markers
                        for (var i = 0; i < 360; i += 30)
                          Transform.rotate(
                            angle: i * pi / 180,
                            child: Column(
                              children: [
                                Container(
                                  height: 8,
                                  width: 2,
                                  color: i % 90 == 0 ? const Color(0xFFE5B96F) : Colors.white10,
                                ),
                                const Spacer(),
                              ],
                            ),
                          ),
                        const Positioned(top: 12, child: Text("N (0°)", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE5B96F), fontSize: 12))),
                        const Positioned(bottom: 12, child: Text("S (180°)", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white30, fontSize: 11))),
                        const Positioned(left: 12, child: Text("W (270°)", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white30, fontSize: 11))),
                        const Positioned(right: 12, child: Text("E (90°)", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white30, fontSize: 11))),
                        
                        // Calculated Qibla arrow indicator
                        Transform.rotate(
                          angle: qiblaAngle * (pi / 180),
                          child: Column(
                            children: [
                              const Icon(Icons.navigation, size: 40, color: Color(0xFFE5B96F)),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: const Color(0xFFE5B96F).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                                child: const Text("QIBLA", style: TextStyle(color: Color(0xFFE5B96F), fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                              ),
                              const Spacer(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              
              Text(
                isMal
                    ? "മുകളിൽ കാണിച്ച കോമ്പസ്സ് പ്രകാരം വടക്ക് ദിശ കണ്ടെത്തുക, ശേഷം നിങ്ങളുടെ ഫോൺ വടക്ക് ഭാഗവുമായി അലൈൻ ചെയ്യുമ്പോൾ പച്ച സൂചി കാണിക്കുന്ന ദിശയാണ് ഖിബ്ല."
                    : "Align your phone's top with North using a physical compass or Google Maps. The gold indicator shows the exact direction of Qibla.",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white60, fontSize: 12, height: 1.5),
              ),
              const SizedBox(height: 32),
              
              // Google Maps button
              ElevatedButton.icon(
                onPressed: () => _launchQiblaMap(position.latitude, position.longitude),
                icon: const Icon(Icons.map_outlined),
                label: Text(isMal ? 'മാപ്പിൽ ഖിബ്ല വരച്ചു കാണിക്കുക' : 'Show Qibla on Satellite Map'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE5B96F),
                  foregroundColor: const Color(0xFF0F2B1D),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 0,
                ),
              ),
              const SizedBox(height: 32),
              const NativeAdWidget(),
            ],
          ),
        );
      },
      loading: () => _buildLoadingView(isMal),
      error: (e, _) => Center(child: Text("Error: $e", style: const TextStyle(color: Colors.red))),
    );
  }

  Widget _buildCompassStreamView(bool isMal, Function s) {
    return StreamBuilder<QiblahDirection>(
      stream: FlutterQiblah.qiblahStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingView(isMal);
        }

        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error ?? 'Unknown error'}", style: const TextStyle(color: Colors.red)));
        }

        final qiblahDirection = snapshot.data;
        if (qiblahDirection == null) {
          return _buildManualQiblaView(isMal);
        }

        // Cancel timeout since stream responded successfully!
        _streamTimeoutTimer?.cancel();

        return Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "${qiblahDirection.direction.toInt()}°",
                  style: const TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: -2,
                  ),
                ),
                const SizedBox(height: 24),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer decorative circle
                    Container(
                      width: 320,
                      height: 320,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withValues(alpha: 0.04), width: 20),
                      ),
                    ),
                    // Compass Rose
                    Transform.rotate(
                      angle: (qiblahDirection.direction * (pi / 180) * -1),
                      child: Container(
                        width: 280,
                        height: 280,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.04),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Compass markers
                            for (var i = 0; i < 360; i += 30)
                              Transform.rotate(
                                angle: i * pi / 180,
                                child: Column(
                                  children: [
                                    Container(
                                      height: 10,
                                      width: 2,
                                      color: i % 90 == 0 ? const Color(0xFFE5B96F) : Colors.white10,
                                    ),
                                    const Spacer(),
                                  ],
                                ),
                              ),
                            const Positioned(
                              top: 20,
                              child: Text("N", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE5B96F), fontSize: 18)),
                            ),
                            const Positioned(
                              bottom: 20,
                              child: Text("S", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white30, fontSize: 18)),
                            ),
                            const Positioned(
                              left: 20,
                              child: Text("W", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white30, fontSize: 18)),
                            ),
                            const Positioned(
                              right: 20,
                              child: Text("E", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white30, fontSize: 18)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Qibla Needle
                    Transform.rotate(
                      angle: (qiblahDirection.qiblah * (pi / 180) * -1),
                      child: Column(
                        children: [
                          const Icon(Icons.location_on, size: 70, color: Color(0xFFE5B96F)),
                          const SizedBox(height: 220),
                        ],
                      ),
                    ),
                    // Center point
                    Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFE5B96F),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 48),
                Text(
                  s('accurate_qibla'),
                  style: const TextStyle(color: Colors.white60, fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
