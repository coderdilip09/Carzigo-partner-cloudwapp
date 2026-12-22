import 'dart:async';

import 'package:carzigo_partner/common_widgets/app_ios_keyboard_done.dart';
import 'package:carzigo_partner/screens/splash/splash_screen.dart';
import 'package:carzigo_partner/services/firebase_service/firebase_service.dart';
import 'package:carzigo_partner/services/navigation_service/navigation_service.dart';
import 'package:carzigo_partner/services/prefs_service/prefs_service.dart';
import 'package:carzigo_partner/theme/app_theme.dart';
import 'package:carzigo_partner/utils/app_strings.dart';
import 'package:country_picker/country_picker.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:toastification/toastification.dart';

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
      await EasyLocalization.ensureInitialized();
      await PrefsService().init();
      // Paint first. Firebase plugin calls can sit forever on iOS and leave
      // the storyboard white if they run before runApp.
      unawaited(FirebaseService().init());
      runApp(
        EasyLocalization(
          supportedLocales: const [Locale('en'), Locale('hi')],
          path: 'assets/translations',
          fallbackLocale: const Locale('en'),
          useOnlyLangCode: true,
          child: const MainApp(),
        ),
      );
    },
    (error, stack) => FirebaseService().recordError(error, stack, fatal: true),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (context, child) {
        return ToastificationWrapper(
          child: MaterialApp(
            title: AppStrings.appName.tr(),
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            navigatorKey: navigatorKey,
            localizationsDelegates: [
              ...context.localizationDelegates,
              CountryLocalizations.delegate,
            ],
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            builder: (context, child) => AppIosNumberKeyboardHost(
              child: child ?? const SizedBox.shrink(),
            ),
            home: const SplashScreen(),
          ),
        );
      },
    );
  }
}
