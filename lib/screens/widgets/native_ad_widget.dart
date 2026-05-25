import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class NativeAdWidget extends StatefulWidget {
  final bool isSmall;
  const NativeAdWidget({super.key, this.isSmall = false});

  @override
  State<NativeAdWidget> createState() => _NativeAdWidgetState();
}

class _NativeAdWidgetState extends State<NativeAdWidget> {
  NativeAd? _nativeAd;
  bool _isAdLoaded = false;
  
  // Replace this with your own Native Ad Unit ID
  final String _adUnitId = 'ca-app-pub-5290024709923218/6679201406';

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  void _loadAd() {
    _nativeAd = NativeAd(
      adUnitId: _adUnitId,
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          debugPrint('$NativeAd loaded.');
          setState(() {
            _isAdLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('$NativeAd failed to load: $error');
          ad.dispose();
        },
      ),
      request: const AdRequest(),
      // Styling it to match Dark Emerald Gold design
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: widget.isSmall ? TemplateType.small : TemplateType.medium,
        mainBackgroundColor: const Color(0xFF0F2B1D),
        cornerRadius: 20.0,
        callToActionTextStyle: NativeTemplateTextStyle(
            textColor: const Color(0xFF0F2B1D),
            backgroundColor: const Color(0xFFE5B96F),
            style: NativeTemplateFontStyle.bold,
            size: 16.0),
        primaryTextStyle: NativeTemplateTextStyle(
            textColor: Colors.white,
            backgroundColor: Colors.transparent,
            style: NativeTemplateFontStyle.bold,
            size: 16.0),
        secondaryTextStyle: NativeTemplateTextStyle(
            textColor: Colors.white70,
            backgroundColor: Colors.transparent,
            style: NativeTemplateFontStyle.normal,
            size: 14.0),
        tertiaryTextStyle: NativeTemplateTextStyle(
            textColor: Colors.white54,
            backgroundColor: Colors.transparent,
            style: NativeTemplateFontStyle.normal,
            size: 14.0),
      ),
    )..load();
  }

  @override
  void dispose() {
    _nativeAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAdLoaded || _nativeAd == null) {
      return const SizedBox();
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F2B1D),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      clipBehavior: Clip.antiAlias,
      width: double.infinity,
      height: widget.isSmall ? 120 : 320,
      child: AdWidget(ad: _nativeAd!),
    );
  }
}
