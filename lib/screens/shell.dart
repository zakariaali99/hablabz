// الشاشة الرئيسية: أربعة تبويبات وشريط سفلي.
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../state/app_store.dart';
import '../theme.dart';
import 'exercises.dart';
import 'plan.dart';
import 'progress.dart';
import 'today.dart';

class Shell extends StatelessWidget {
  const Shell({super.key});

  static const _tabs = [
    ('يومي', Icons.wb_sunny_outlined, TodayScreen()),
    ('التمارين', Icons.fitness_center_rounded, ExercisesScreen()),
    ('الجدول', Icons.calendar_today_outlined, PlanScreen()),
    ('التقدم', Icons.bar_chart_rounded, ProgressScreen()),
  ];

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final now = store.tab;
    return PopScope(
      // زر الرجوع يعيد إلى «يومي» قبل الخروج من التطبيق.
      canPop: now == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) store.openTab(0);
      },
      child: AnnotatedRegion(
        value: now == 0
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: Scaffold(
          body: KeyedSubtree(key: ValueKey(now), child: _tabs[now].$3),
          bottomNavigationBar: Material(
            color: Colors.white,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: C.line)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                  child: Row(
                    children: [
                      for (final (i, t) in _tabs.indexed)
                        Expanded(
                          child: Semantics(
                            selected: i == now,
                            button: true,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => store.openTab(i),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      t.$2,
                                      size: 25,
                                      color: i == now ? C.teal : C.soft,
                                    ),
                                    const SizedBox(height: 2),
                                    FittedBox(
                                      child: Text(
                                        t.$1,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          height: 1.4,
                                          color: i == now ? C.pine : C.soft,
                                          fontWeight: i == now
                                              ? FontWeight.w600
                                              : null,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
