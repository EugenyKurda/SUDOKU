import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/storage.dart';
import 'l10n/strings.dart';
import 'music/music_player.dart';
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
                child: ColoredBox(
                  color: colors.kami,
                  child: AppHost(child: child!),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Keeps the app in step with the world: the music follows its switch and stops while
/// the app is in the background; the day's page turns at midnight.
class AppHost extends ConsumerStatefulWidget {
  final Widget child;
  const AppHost({super.key, required this.child});

  @override
  ConsumerState<AppHost> createState() => _AppHostState();
}

class _AppHostState extends ConsumerState<AppHost> with WidgetsBindingObserver {
  Timer? _minute;
  bool _front = true;
  late final MusicPlayer _player = ref.read(musicPlayerProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _minute = Timer.periodic(const Duration(minutes: 1), (_) => ref.read(todayProvider.notifier).refresh());
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _minute?.cancel();
    _player.stop();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final front = state == AppLifecycleState.resumed;
    if (front == _front) return;
    _front = front;
    if (front) ref.read(todayProvider.notifier).refresh();
    _sync();
  }

  void _sync() {
    if (!mounted) return;
    if (_front && ref.read(settingsProvider).music) {
      _player.play();
    } else {
      _player.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(settingsProvider.select((s) => s.music), (_, _) => _sync());
    return widget.child;
  }
}
