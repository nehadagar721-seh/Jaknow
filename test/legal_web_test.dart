import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/legal_to_web.dart';

void main() {
  test('the public web pages match the app’s legal text', () {
    webPages().forEach((path, text) {
      final file = File('docs/$path');
      expect(file.existsSync(), isTrue, reason: 'docs/$path is missing');
      expect(
        file.readAsStringSync(),
        text,
        reason:
            'docs/$path is out of date: run dart run tool/legal_to_web.dart',
      );
    });
  });

  test('the deletion page explains both ways and what is deleted', () {
    final page = webPages()['delete-account/index.html']!;
    expect(page, contains('Delete my account'));
    expect(page, contains('Without the app'));
    expect(page, contains('What is deleted'));
  });
}
