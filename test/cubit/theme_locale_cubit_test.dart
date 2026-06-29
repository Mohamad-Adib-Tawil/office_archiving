import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:office_archiving/cubit/locale_cubit/locale_cubit.dart';
import 'package:office_archiving/cubit/theme_cubit/theme_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ThemeCubit', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('initial state is AppTheme.midnight', () {
      final cubit = ThemeCubit();
      expect(cubit.state, AppTheme.midnight);
      cubit.close();
    });

    test('setTheme changes state', () async {
      final cubit = ThemeCubit();
      await cubit.setTheme(AppTheme.glacierBlue);
      expect(cubit.state, AppTheme.glacierBlue);
      cubit.close();
    });

    test('cycle advances to next theme', () async {
      final cubit = ThemeCubit();
      final initial = cubit.state;
      cubit.cycle();
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isNot(initial));
      cubit.close();
    });

    test('setTheme persists and reloads correctly', () async {
      final cubit = ThemeCubit();
      await cubit.setTheme(AppTheme.sunsetAmber);
      cubit.close();

      final reloaded = ThemeCubit();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(reloaded.state, AppTheme.sunsetAmber);
      reloaded.close();
    });

    test('initial param bypasses SharedPreferences load', () {
      final cubit = ThemeCubit(initial: AppTheme.jadeForest);
      expect(cubit.state, AppTheme.jadeForest);
      cubit.close();
    });

    test('customPrimary is initially null', () {
      final cubit = ThemeCubit();
      expect(cubit.customPrimary, isNull);
      cubit.close();
    });
  });

  group('LocaleCubit', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('initial state is Locale(en)', () {
      final cubit = LocaleCubit();
      expect(cubit.state, const Locale('en'));
      cubit.close();
    });

    test('setLocale changes state', () async {
      final cubit = LocaleCubit();
      await cubit.setLocale(const Locale('ar'));
      expect(cubit.state, const Locale('ar'));
      cubit.close();
    });

    test('toggle switches en → ar → en', () async {
      final cubit = LocaleCubit();
      await cubit.toggle();
      expect(cubit.state, const Locale('ar'));
      await cubit.toggle();
      expect(cubit.state, const Locale('en'));
      cubit.close();
    });

    test('persists and reloads locale', () async {
      final write = LocaleCubit();
      await write.setLocale(const Locale('ar'));
      write.close();

      final read = LocaleCubit();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(read.state, const Locale('ar'));
      read.close();
    });

    test('initial param bypasses SharedPreferences load', () {
      final cubit = LocaleCubit(initial: const Locale('ar'));
      expect(cubit.state, const Locale('ar'));
      cubit.close();
    });
  });
}
