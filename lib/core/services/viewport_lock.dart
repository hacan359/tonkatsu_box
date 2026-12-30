const String _maximumScale = 'maximum-scale';
const String _userScalable = 'user-scalable';

/// A viewport `content` the browser cannot zoom: focusing a small text field
/// zooms a scalable page in, and the Flutter view keeps its unzoomed size.
String lockViewportScale(String content) {
  final Iterable<String> kept = content
      .split(',')
      .map((String descriptor) => descriptor.trim())
      .where(
        (String descriptor) =>
            descriptor.isNotEmpty &&
            !descriptor.startsWith(_maximumScale) &&
            !descriptor.startsWith(_userScalable),
      );
  return <String>[
    ...kept,
    '$_maximumScale=1.0',
    '$_userScalable=no',
  ].join(', ');
}
