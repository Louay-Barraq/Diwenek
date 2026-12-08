import 'package:diwenek/core/constants/app_fonts.dart';
import 'package:diwenek/core/constants/app_limits.dart';
import 'package:diwenek/features/editor/presentation/widgets/poem_card_preview.dart';
import 'package:diwenek/features/extraction/data/link_preview_service.dart';
import 'package:diwenek/features/extraction/data/usage_quota_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UsageQuotaService.remainingFrom', () {
    const limit = AppLimits.freeDailyExtractions;

    test('full quota with no document or a previous day', () {
      expect(UsageQuotaService.remainingFrom(null), limit);
      expect(UsageQuotaService.remainingFrom({'day': '2000-01-01', 'count': 3}), limit);
    });

    test('subtracts today\'s usage and never goes negative', () {
      final today = UsageQuotaService.today();
      expect(UsageQuotaService.remainingFrom({'day': today, 'count': 1}), limit - 1);
      expect(UsageQuotaService.remainingFrom({'day': today, 'count': 99}), 0);
    });

    test('today() is a zero-padded UTC date', () {
      expect(UsageQuotaService.today(), matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')));
    });
  });

  group('LinkPreviewService', () {
    test('extracts the first url from shared text', () {
      expect(
        LinkPreviewService.extractUrl('شاهد هذا https://vm.tiktok.com/ZM123/ رائع'),
        'https://vm.tiktok.com/ZM123/',
      );
      expect(LinkPreviewService.extractUrl('no link here'), isNull);
    });

    test('recognises supported platforms only', () {
      expect(LinkPreviewService.platformOf('https://www.tiktok.com/@a/video/1'), 'TikTok');
      expect(LinkPreviewService.platformOf('https://vm.tiktok.com/x'), 'TikTok');
      expect(LinkPreviewService.platformOf('https://youtu.be/abc'), 'YouTube');
      expect(LinkPreviewService.platformOf('https://m.youtube.com/shorts/abc'), 'YouTube');
      expect(LinkPreviewService.platformOf('https://notyoutube.com/x'), isNull);
      expect(LinkPreviewService.platformOf('https://instagram.com/p/1'), isNull);
    });
  });

  group('PoemCardPreview.versesFromText', () {
    test('splits legacy lines on wide gaps, tabs and asterisks', () {
      final verses = PoemCardPreview.versesFromText('صدر أول   عجز أول\nصدر\tعجز\nصدر * عجز\n\nبيت واحد');
      expect(verses.map((v) => v.sadr), ['صدر أول', 'صدر', 'صدر', 'بيت واحد']);
      expect(verses.map((v) => v.ajuz), ['عجز أول', 'عجز', 'عجز', '']);
    });
  });

  group('CardFont', () {
    test('free fonts exist and unknown ids fall back', () {
      expect(CardFont.all.where((f) => !f.isPro), isNotEmpty);
      expect(CardFont.familyFor('أميري'), 'Amiri');
      expect(CardFont.byId('does-not-exist'), CardFont.all.first);
    });
  });
}
