// أول شاشة.
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/profile.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/figure.dart';
import 'setup.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => DarkPage(
    child: Column(
      children: [
        const SizedBox(height: 12),
        const Text(
          'حبلبز',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
        ),
        const Expanded(
          child: ClipRect(
            child: MovingFigure('rope', sex: Sex.male, zoom: 1.35),
          ),
        ),
        const Text(
          'يومك كله محسوب',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 31, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        const Text(
          'خطواتك وتمارينك وحرق جسمك،\nبأرقام مبنية على بياناتك أنت.',
          textAlign: TextAlign.center,
          style: TextStyle(color: C.onDark),
        ),
        const SizedBox(height: 24),
        BigButton(
          'ابدأ بإدخال بياناتك',
          look: ButtonLook.amber,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SetupScreen(step: 0)),
          ),
        ),
      ],
    ),
  );
}

/// خلفية خضراء داكنة ونص أبيض.
class DarkPage extends StatelessWidget {
  const DarkPage({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(24, 16, 24, 20),
  });
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      backgroundColor: C.deep,
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: darkGlow),
        child: SafeArea(
          child: Padding(
            padding: padding,
            child: SizedBox(
              width: double.infinity,
              child: IconTheme.merge(
                data: const IconThemeData(color: Colors.white),
                child: DefaultTextStyle.merge(
                  style: const TextStyle(color: Colors.white),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
