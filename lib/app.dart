import 'package:flutter/material.dart';
import 'core/constants/app_theme.dart';
import 'routes/app_router.dart';

// Root MaterialApp widget. Configures theme, routes, and initial route.
class SAMSApp extends StatelessWidget {
  const SAMSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SAMS',
      theme: AppTheme.themeData,
      routerConfig: AppRouter.router,
      debugShowCheckedModeBanner: false,
    );
  }
}
