import 'dart:async';

import 'package:flutter/services.dart';

class IncomingPdf {
  IncomingPdf({
    MethodChannel? methods,
    EventChannel? events,
  })  : _methods = methods ?? const MethodChannel('com.sgapps.pdf_free/pdf'),
        _events = events ?? const EventChannel('com.sgapps.pdf_free/pdf_events');

  final MethodChannel _methods;
  final EventChannel _events;

  Future<String?> takeInitialPath() async {
    try {
      return await _methods.invokeMethod<String>('getInitialPdf');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Stream<String> paths() {
    return _events.receiveBroadcastStream().map((event) => event as String);
  }
}
