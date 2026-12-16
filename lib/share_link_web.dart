import 'dart:js_interop';

const supportsShareLink = true;

@JS('window.open')
external JSAny? _open(JSString url, JSString target, JSString features);

void openShareLink(String url) {
  _open(url.toJS, '_blank'.toJS, 'noopener,noreferrer'.toJS);
}
