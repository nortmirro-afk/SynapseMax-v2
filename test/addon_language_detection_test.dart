import 'package:flutter_test/flutter_test.dart';
import 'package:vyse_tv/data/sources/addons.dart';

void main() {
  final addon = Addon(
    manifestUrl: 'https://example.com/manifest.json',
    id: 'language-test',
    name: 'Language test',
    streams: true,
  );

  test('recognises Hindi dubbed releases without the remote badge template', () {
    final stream = AddonStream.parse(addon, {
      'url': 'https://example.com/movie.mkv',
      'name': '1080p WEB-DL Hindi Dubbed',
    });
    expect(stream, isNotNull);
    expect(stream!.languages, contains('Hindi'));
  });

  test('recognises other language names and common release codes', () {
    final tamil = AddonStream.parse(addon, {
      'url': 'https://example.com/movie-tam.mkv',
      'name': '2160p Tamil',
    });
    final spanish = AddonStream.parse(addon, {
      'url': 'https://example.com/movie.mkv',
      'name': '1080p spa audio',
    });
    expect(tamil!.languages, contains('Tamil'));
    expect(spanish!.languages, contains('Spanish'));
  });
}
