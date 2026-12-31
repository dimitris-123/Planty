import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract final class LightSensorService {
  static const _channel = EventChannel('planty/ambient_light');

  /// Null means no current measurement. Zero is a valid reading in darkness.
  /// Cancelling the last subscription releases the Android sensor listener.
  static final Stream<double?> lux =
      kIsWeb || defaultTargetPlatform != TargetPlatform.android
      ? Stream<double?>.multi((controller) {
          controller.add(null);
          controller.close();
        }, isBroadcast: true)
      : _channel.receiveBroadcastStream().transform(
          StreamTransformer<dynamic, double?>.fromHandlers(
            handleData: (value, sink) {
              sink.add(
                value is num && value.isFinite && value >= 0
                    ? value.toDouble()
                    : null,
              );
            },
            handleError: (_, _, sink) => sink.add(null),
          ),
        );
}
