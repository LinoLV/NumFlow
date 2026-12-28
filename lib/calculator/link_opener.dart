import 'link_opener_io.dart' if (dart.library.html) 'link_opener_web.dart';

Future<bool> openExternalLink(String url) => openLink(url);
