import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth.dart';

const ink = Color(0xff0a161c), mint = Color(0xff00aa80);
Widget art(String name, double height) => Image.asset(
  'assets/$name.png',
  height: height,
  fit: BoxFit.contain,
  filterQuality: FilterQuality.high,
);
Widget title(String label) => Text(
  label,
  textAlign: TextAlign.center,
  style: const TextStyle(
    fontSize: 27,
    height: 1.15,
    fontWeight: FontWeight.w800,
  ),
);
Widget action(String label, VoidCallback? tap) => Consumer<Auth>(
  builder: (_, a, child) => FilledButton(
    onPressed: a.busy ? null : tap,
    child: a.busy
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(label),
  ),
);
Widget page(BuildContext context, List<Widget> children) => SafeArea(
  child: ListView(
    padding: const EdgeInsets.all(22),
    children: [
      for (final item in children)
        Padding(padding: const EdgeInsets.only(bottom: 16), child: item),
    ],
  ),
);
