import 'package:auth_app/data/services/service_icon_loader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('successful SVG downloads are reused between cards', () async {
    var requests = 0;
    const svg =
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path d="M0 0h24v24H0z"/></svg>';
    await http.runWithClient(
      () async {
        expect(
          await ServiceIconLoader.load(
            'https://thesvg.org/icons/test-cache/default.svg',
          ),
          svg,
        );
        expect(
          await ServiceIconLoader.load(
            'https://thesvg.org/icons/test-cache/default.svg',
          ),
          svg,
        );
        expect(requests, 1);
      },
      () => MockClient((_) async {
        requests++;
        return http.Response(svg, 200);
      }),
    );
  });

  test('missing, non-SVG and offline responses produce a fallback', () async {
    for (final response in [
      http.Response('Missing', 404),
      http.Response('<html>Unavailable</html>', 200),
    ]) {
      await http.runWithClient(() async {
        expect(
          await ServiceIconLoader.fetch(
            'https://thesvg.org/icons/test/default.svg',
          ),
          isNull,
        );
      }, () => MockClient((_) async => response));
    }
    await http.runWithClient(() async {
      expect(
        await ServiceIconLoader.fetch(
          'https://thesvg.org/icons/offline/default.svg',
        ),
        isNull,
      );
    }, () => MockClient((_) async => throw http.ClientException('Offline')));
  });
}
