import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/services/sentry_reporter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SentryReporter.init();
  runApp(
    const ProviderScope(
      child: UptimeTechnicianApp(),
    ),
  );
}
