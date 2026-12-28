// الوصول إلى الهاتف: حساس الخطوات وإبقاء الشاشة مضاءة.
// الطرف الآخر من هذه القنوات في MainActivity.kt.
import 'package:flutter/services.dart';

enum SensorState {
  unknown, // لم نسأل بعد
  denied, // رُفض الإذن
  missing, // لا يوجد حساس
  on,
}

abstract class Device {
  /// حالة الحساس. مع [ask] يظهر طلب الإذن إن لزم.
  Future<SensorState> stepSensor({bool ask = false});

  /// مجموع الخطوات منذ تشغيل الهاتف، كلما تغيّر.
  Stream<int> get stepTotals;

  Future<void> keepAwake(bool on);
}

class PhoneDevice implements Device {
  static const _calls = MethodChannel('hablabz/device');
  static const _steps = EventChannel('hablabz/steps');

  @override
  Future<SensorState> stepSensor({bool ask = false}) async {
    try {
      final state = await _calls.invokeMethod<String>('stepSensor', ask);
      return SensorState.values.byName(state ?? 'missing');
    } on PlatformException {
      return SensorState.missing;
    } on MissingPluginException {
      return SensorState.missing;
    }
  }

  @override
  late final Stream<int> stepTotals = _steps.receiveBroadcastStream().map(
    (e) => e as int,
  );

  @override
  Future<void> keepAwake(bool on) async {
    try {
      await _calls.invokeMethod('keepAwake', on);
    } on MissingPluginException {
      // ليس أندرويد، فلا شيء نفعله.
    }
  }
}
