import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/constants.dart';
import '../services/ad_service.dart';

/// Bottom banner used on every screen. Ads are the primary monetisation of
/// the free app.
class AdBanner extends StatefulWidget {
  const AdBanner({super.key});

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? _ad;
  bool _loaded = false;
  int _retries = 0;

  @override
  void initState() {
    super.initState();
    final cached = AdService.instance.takeBanner();
    if (cached != null) {
      _ad = cached;
      _loaded = true;
    } else {
      _load();
    }
  }

  void _load() {
    if (_retries >= 3) return;
    BannerAd(
      adUnitId: AppConstants.admobBannerUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _ad = ad as BannerAd;
            _loaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          _retries++;
          debugPrint('[AdBanner] load failed: $error (${_retries}/3)');
          Future.delayed(const Duration(seconds: 5), () {
            if (mounted) _load();
          });
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _ad == null) {
      return const SizedBox(height: 52);
    }
    return SafeArea(
      top: false,
      child: SizedBox(
        height: _ad!.size.height.toDouble(),
        width: double.infinity,
        child: AdWidget(ad: _ad!),
      ),
    );
  }
}
