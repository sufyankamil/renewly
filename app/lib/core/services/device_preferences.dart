import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'device_preferences.g.dart';

/// Small flags that belong to this device only and never sync, such as whether onboarding
/// was seen. Item data lives in drift (AGENTS.md §5), never here.
abstract interface class DevicePreferences {
  bool? getBool(String key);

  Future<void> setBool(String key, {required bool value});
}

/// [DevicePreferences] backed by shared_preferences, read once at start-up so lookups are
/// synchronous.
class SharedDevicePreferences implements DevicePreferences {
  const new _(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static Future<SharedDevicePreferences> load() async => SharedDevicePreferences._(
    await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    ),
  );

  @override
  bool? getBool(String key) => _prefs.getBool(key);

  @override
  Future<void> setBool(String key, {required bool value}) => _prefs.setBool(key, value);
}

/// The device preferences. `main.dart` overrides this with the loaded store; tests override
/// it with an in-memory one.
@Riverpod(keepAlive: true)
DevicePreferences devicePreferences(Ref ref) =>
    throw UnimplementedError('Override devicePreferencesProvider with the loaded preferences.');
