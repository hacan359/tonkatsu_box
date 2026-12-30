import 'package:flutter/services.dart';
import 'package:web/web.dart' as web;

import 'viewport_lock.dart';

/// No local database in the browser — the DAOs are RPC stubs. The one thing to
/// switch off is the native menu, which would cover our own right-click menus.
void initPlatform() {
  BrowserContextMenu.disableContextMenu();
  _lockViewportScale();
}

// The engine replaces any viewport tag from index.html with its own zoomable
// one, so the lock has to be applied to that tag after the engine starts.
void _lockViewportScale() {
  final web.Element? meta = web.document.head?.querySelector(
    'meta[name="viewport"][flt-viewport]',
  );
  if (meta == null) return;
  meta.setAttribute(
    'content',
    lockViewportScale(meta.getAttribute('content') ?? ''),
  );
}
