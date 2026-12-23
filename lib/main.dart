import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/auth.dart';
import 'views/welcome.dart';
import 'views/login.dart';
import 'views/home.dart';
import 'widgets/common.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => Auth()..start(),
    child: MaterialApp(
      title: 'GoLoad',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: mint),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: ink,
            foregroundColor: Colors.white,
            minimumSize: const Size(64, 54),
          ),
        ),
      ),
      home: const Root(),
    ),
  );
}

class Root extends StatefulWidget {
  const Root({super.key});

  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> {
  int? _shownErrorVersion;
  bool _dialogOpen = false;

  void _presentError(Auth auth) {
    final message = auth.error;
    if (message == null ||
        _dialogOpen ||
        _shownErrorVersion == auth.errorVersion) {
      return;
    }
    final version = auth.errorVersion;
    _shownErrorVersion = version;
    _dialogOpen = true;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (auth.error != message || auth.errorVersion != version) {
        setState(() => _dialogOpen = false);
        return;
      }
      try {
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 42,
              vertical: 24,
            ),
            contentPadding: const EdgeInsets.fromLTRB(24, 25, 24, 16),
            actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            content: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, height: 1.4, color: ink),
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text(
                    'OK',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        );
      } finally {
        if (mounted) setState(() => _dialogOpen = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final a = context.watch<Auth>();
    _presentError(a);
    final screen = switch (a.stage) {
      Stage.splash => Center(
        child: a.error == null
            ? TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 750),
                tween: Tween(begin: 0.0, end: 1.0),
                builder: (_, v, child) => Opacity(opacity: v, child: child),
                child: art('logo', 165),
              )
            : action('Retry', a.start),
      ),
      Stage.language => language(context, a),
      Stage.intro => const Intro(),
      Stage.phone => const Login(),
      Stage.code => Verification(key: ObjectKey(a.challenge)),
      Stage.home => const Home(),
    };
    return Directionality(
      textDirection: a.ar ? TextDirection.rtl : TextDirection.ltr,
      child: PopScope(
        canPop: a.stage != Stage.code && !a.busy,
        onPopInvokedWithResult: (popped, _) {
          if (!popped && a.stage == Stage.code) a.phone();
        },
        child: Scaffold(
          backgroundColor: a.stage == Stage.splash ? ink : Colors.white,
          body: DecoratedBox(
            decoration: BoxDecoration(
              image: a.stage == Stage.splash
                  ? null
                  : const DecorationImage(
                      image: AssetImage('assets/elegant_white_background.png'),
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
            ),
            child: Column(
              children: [
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: KeyedSubtree(key: ValueKey(a.stage), child: screen),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
