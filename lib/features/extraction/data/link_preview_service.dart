import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../../core/errors/app_exception.dart';

/// Public metadata of a video post, obtained through the platform's official
/// oEmbed endpoint. Diwenek never downloads the video itself from a link.
class LinkPreview {
  final String url;
  final String platform;
  final String caption;
  final String? author;
  final String? thumbnailUrl;
  final Uint8List? thumbnail;

  /// Whether there's anything for the AI to read.
  bool get hasContent => caption.isNotEmpty || thumbnail != null;

  const LinkPreview({
    required this.url,
    required this.platform,
    required this.caption,
    this.author,
    this.thumbnailUrl,
    this.thumbnail,
  });
}

class LinkPreviewService {
  LinkPreviewService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static final _urlPattern = RegExp(r'https?://[^\s]+', caseSensitive: false);

  /// Pulls the first URL out of shared text such as "Check this! https://…".
  static String? extractUrl(String text) => _urlPattern.firstMatch(text)?.group(0);

  static String? platformOf(String url) {
    final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
    bool isHost(String domain) => host == domain || host.endsWith('.$domain');
    if (isHost('tiktok.com')) return 'TikTok';
    if (isHost('youtube.com') || host == 'youtu.be') return 'YouTube';
    return null;
  }

  Future<LinkPreview> fetch(String rawUrl) async {
    final url = extractUrl(rawUrl) ?? rawUrl.trim();
    final platform = platformOf(url);
    if (platform == null) {
      throw const AppException('الروابط المدعومة حالياً: تيك توك ويوتيوب.');
    }
    final endpoint = platform == 'TikTok'
        ? Uri.https('www.tiktok.com', '/oembed', {'url': url})
        : Uri.https('www.youtube.com', '/oembed', {'url': url, 'format': 'json'});

    final res = await _client.get(endpoint).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw const AppException('تعذّر قراءة الرابط. تأكد أنه رابط منشور عام.');
    }
    final json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final caption = (json['title'] as String? ?? '').trim();
    final thumbUrl = json['thumbnail_url'] as String?;

    Uint8List? thumb;
    if (thumbUrl != null) {
      try {
        final t = await _client.get(Uri.parse(thumbUrl)).timeout(const Duration(seconds: 15));
        if (t.statusCode == 200) thumb = t.bodyBytes;
      } catch (_) {}
    }

    return LinkPreview(
      url: url,
      platform: platform,
      caption: caption,
      author: json['author_name'] as String?,
      thumbnailUrl: thumbUrl,
      thumbnail: thumb,
    );
  }
}
