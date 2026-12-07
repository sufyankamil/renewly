import 'package:renewly/core/utils/due_date.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clock.g.dart';

/// Today's calendar date. Override in tests to make date logic deterministic.
@riverpod
DateTime today(Ref ref) => dateOnly(DateTime.now());
