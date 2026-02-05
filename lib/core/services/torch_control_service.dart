import 'package:torch_light/torch_light.dart';

/// Service to control device flashlight/torch
class TorchControlService {
  bool _isTorchOn = false;
  
  bool get isTorchOn => _isTorchOn;

  /// Check if torch is available on this device
  Future<bool> isTorchAvailable() async {
    try {
      return await TorchLight.isTorchAvailable();
    } catch (e) {
      return false;
    }
  }

  /// Turn torch on
  Future<bool> turnOn() async {
    try {
      await TorchLight.enableTorch();
      _isTorchOn = true;
      return true;
    } catch (e) {
      _isTorchOn = false;
      return false;
    }
  }

  /// Turn torch off
  Future<bool> turnOff() async {
    try {
      await TorchLight.disableTorch();
      _isTorchOn = false;
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Flash torch for specified duration
  Future<void> flash(int durationMs) async {
    await turnOn();
    await Future.delayed(Duration(milliseconds: durationMs));
    await turnOff();
  }

  /// Perform swinging flashlight test
  /// Alternates torch on/off for specified number of cycles
  Future<void> swingingFlash({
    required int cycles,
    required int onDurationMs,
    required int offDurationMs,
  }) async {
    for (int i = 0; i < cycles; i++) {
      await turnOn();
      await Future.delayed(Duration(milliseconds: onDurationMs));
      await turnOff();
      if (i < cycles - 1) { // Don't wait after last cycle
        await Future.delayed(Duration(milliseconds: offDurationMs));
      }
    }
  }

  /// Pulse torch (for visual feedback)
  Future<void> pulse({int count = 3, int durationMs = 100}) async {
    for (int i = 0; i < count; i++) {
      await flash(durationMs);
      if (i < count - 1) {
        await Future.delayed(Duration(milliseconds: durationMs));
      }
    }
  }

  /// Ensure torch is off when service is disposed
  Future<void> dispose() async {
    if (_isTorchOn) {
      await turnOff();
    }
  }
}
