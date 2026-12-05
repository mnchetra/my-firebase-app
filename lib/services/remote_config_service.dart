import 'package:firebase_remote_config/firebase_remote_config.dart';

class RemoteConfigService {
  final FirebaseRemoteConfig _rc = FirebaseRemoteConfig.instance;

  Future<({bool showPromo, String promoText})> fetchBanner() async {
    try {
      await _rc.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: Duration.zero,
        ),
      );
      await _rc.setDefaults({
        'show_promo': true,
        'promo_banner': 'Welcome! Check out our latest deals.',
      });
      await _rc.fetchAndActivate();

      return (
        showPromo: _rc.getBool('show_promo'),
        promoText: _rc.getString('promo_banner'),
      );
    } catch (_) {
      return (showPromo: false, promoText: '');
    }
  }
}
