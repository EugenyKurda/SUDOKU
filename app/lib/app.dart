import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/storage.dart';
import 'l10n/strings.dart';
import 'screens/home_screen.dart';
import 'state.dart';
import 'ui/theme.dart';

/// At the first start the phone's language; Russian is the main one.
Lang deviceLang() => PlatformDispatcher.instance.locale.languageCode == 'ru' ? Lang.ru : Lang.en;

/// Screens change by tone only: a 160ms fade, no slides or springs.
PageRoute<T> fadeRoute<T>(WidgetBuilder builder, {RouteSettings? settings}) => PageRouteBuilder<T>(
  settings: settings,
  transitionDuration: inkFade,
  reverseTransitionDuration: inkFade,
  pageBuilder: (context, _, _) => builder(context),
  transitionsBuilder: (context, animation, _, child) => FadeTransition(
    opacity: CurvedAnimation(parent: animation, curve: inkCurve),
    child: child,
  ),
);

class SudokuApp extends ConsumerWidget {
  const SudokuApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final strings = Strings.forLang(settings.lang ?? deviceLang());
    return WidgetsApp(
      title: strings.app,
      color: InkColors.light.sumi,
      debugShowCheckedModeBanner: false,
      locale: Locale(strings.lang.name),
      supportedLocales: const [Locale('ru'), Locale('en')],
      pageRouteBuilder: <T>(RouteSettings s, WidgetBuilder b) => fadeRoute<T>(b, settings: s),
      home: const HomeScreen(),
      builder: (context, child) {
        final dark = switch (settings.theme) {
          ThemeChoice.paper => false,
          ThemeChoice.lacquer => true,
          ThemeChoice.auto => MediaQuery.platformBrightnessOf(context) == Brightness.dark,
        };
        final colors = dark ? InkColors.dark : InkColors.light;
        final bars = dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: bars.copyWith(statusBarColor: const Color(0x00000000), systemNavigationBarColor: colors.kami),
          child: SudokuTheme(
            colors: colors,
            child: StringsScope(
              strings: strings,
              child: DefaultTextStyle(
                style: inkStyle(InkType.uiBody, colors.sumi),
                child: ColoredBox(color: colors.kami, child: child!),
              ),
            ),
          ),
        );
      },
    );
  }
}
