/// The step sensor through the pedometer plugin, and the "physical
/// activity" permission (Android 10+) through permission_handler.
library;

import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../domain/services/step_counter.dart';

class PedometerStepCounter implements StepCounter {
  @override
  Future<StepAccess> check() async =>
      _access(await Permission.activityRecognition.status);

  @override
  Future<StepAccess> request() async =>
      _access(await Permission.activityRecognition.request());

  @override
  Stream<int> totals() => Pedometer.stepCountStream.map((e) => e.steps);

  static StepAccess _access(PermissionStatus s) => switch (s) {
    PermissionStatus.granted || PermissionStatus.limited => StepAccess.granted,
    PermissionStatus.permanentlyDenied ||
    PermissionStatus.restricted => StepAccess.deniedForever,
    _ => StepAccess.denied,
  };
}
