import 'package:flutter_test/flutter_test.dart';

import 'package:echobeat/routes/routes_names.dart';

void main() {
  test('declares the home route', () {
    expect(RoutesNames.home, '/');
    expect(RoutesNames.homeNamed, 'home');
  });
}
