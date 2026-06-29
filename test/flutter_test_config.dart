import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();

  return AlchemistConfig.runWithConfig(
    config: const AlchemistConfig(
      forceUpdateGoldenFiles: false,
      // Only run CI goldens (stable across platforms); disable platform goldens
      // to avoid macOS/Linux rendering differences in CI.
      platformGoldensConfig: PlatformGoldensConfig(enabled: false),
      ciGoldensConfig: CiGoldensConfig(
        enabled: true,
        renderShadows: false,
        obscureText: false,
      ),
    ),
    run: testMain,
  );
}
