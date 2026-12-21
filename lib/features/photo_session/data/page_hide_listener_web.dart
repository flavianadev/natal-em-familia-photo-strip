import 'dart:js_interop';

import 'package:web/web.dart' as web;

void Function() listenForPageHide(void Function() callback) {
  void listener(web.Event _) => callback();
  final jsListener = listener.toJS;
  web.window.addEventListener('pagehide', jsListener);
  return () => web.window.removeEventListener('pagehide', jsListener);
}
