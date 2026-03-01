import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';

class DeepLinkNotifier extends ChangeNotifier {
  final AppLinks _appLinks;

  Uri? pendingLink;

  StreamSubscription<Uri>? _subscription;

  DeepLinkNotifier({AppLinks? appLinks}) : _appLinks = appLinks ?? AppLinks() {
    _init();
  }

  Future<void> _init() async {
    // Check for link that opened the app cold
    final initial = await _appLinks.getInitialLink();
    if (initial != null && _isInviteLink(initial)) {
      pendingLink = initial;
      notifyListeners();
    }

    // Listen for links received while app is running
    _subscription = _appLinks.uriLinkStream.listen((uri) {
      if (_isInviteLink(uri)) {
        pendingLink = uri;
        notifyListeners();
      }
    });
  }

  /// Returns the pending path (e.g. "/invite/ABC12345") and clears it.
  String? consume() {
    final path = pendingLink?.path;
    pendingLink = null;
    return path;
  }

  bool _isInviteLink(Uri uri) => uri.path.startsWith('/invite');

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
