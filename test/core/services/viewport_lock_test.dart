import 'package:flutter_test/flutter_test.dart';
import 'package:tonkatsu_box/core/services/viewport_lock.dart';

void main() {
  group('lockViewportScale', () {
    test('should replace the zoomable maximum scale', () {
      expect(
        lockViewportScale(
          'width=device-width, initial-scale=1.0, maximum-scale=5.0',
        ),
        'width=device-width, initial-scale=1.0, maximum-scale=1.0, '
        'user-scalable=no',
      );
    });

    test('should keep descriptors it does not own', () {
      expect(
        lockViewportScale(
          'width=device-width, maximum-scale=5.0, viewport-fit=cover',
        ),
        'width=device-width, viewport-fit=cover, maximum-scale=1.0, '
        'user-scalable=no',
      );
    });

    test('should replace an existing user-scalable descriptor', () {
      expect(
        lockViewportScale('width=device-width,user-scalable=yes'),
        'width=device-width, maximum-scale=1.0, user-scalable=no',
      );
    });

    test('should lock an empty content', () {
      expect(lockViewportScale(''), 'maximum-scale=1.0, user-scalable=no');
    });

    test('should be idempotent', () {
      final String locked = lockViewportScale(
        'width=device-width, initial-scale=1.0, maximum-scale=5.0',
      );

      expect(lockViewportScale(locked), locked);
    });
  });
}
