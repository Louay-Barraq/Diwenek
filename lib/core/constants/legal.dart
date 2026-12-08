import 'package:url_launcher/url_launcher.dart';

/// Public pages hosted on GitHub Pages from the repository's `docs/` folder.
abstract final class Legal {
  static const _base = 'https://louay-barraq.github.io/Diwenek';
  static final privacy = Uri.parse('$_base/privacy.html');
  static final terms = Uri.parse('$_base/terms.html');
  static final deleteAccount = Uri.parse('$_base/delete-account.html');
  static final support = Uri.parse('mailto:louaybarraq@gmail.com?subject=%D8%AF%D9%8A%D9%88%D8%A7%D9%86%D9%83');
  static const playStore = 'https://play.google.com/store/apps/details?id=com.louaybarraq.diwenek';

  static Future<void> open(Uri uri) => launchUrl(uri, mode: LaunchMode.externalApplication);
}
