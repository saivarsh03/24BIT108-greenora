import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/app/router/app_router.dart';
import 'package:greenora/app/theme/app_theme.dart';
import 'package:greenora/core/constants/app_constants.dart';
import 'package:material_ui/material_ui.dart';

/// Root widget for the Greenora application.
class GreenoraApp extends ConsumerWidget {
  const GreenoraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
