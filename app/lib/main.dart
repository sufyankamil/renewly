import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:renewly/app.dart';

/// Bootstrap only. App-wide setup (database, notifications, Supabase) is added here by
/// the issues that introduce them, never feature logic.
void main() {
  runApp(const ProviderScope(child: RenewlyApp()));
}
