// حالة التطبيق كلها في مكان واحد. الشاشات تقرأ منه وتستدعي دواله،
// وكل تغيير يُحفظ على الهاتف ويُعيد رسم الشاشات.
import 'dart:async';

import 'package:flutter/widgets.dart';

import '../logic/burn.dart';
import '../logic/coach.dart';
import '../logic/day_clock.dart';
import '../logic/step_counter.dart';
import '../logic/text.dart';
import '../models/day.dart';
import '../models/profile.dart';
import '../services/device.dart';
import '../services/reminders.dart';
import 'storage.dart';

class AppStore extends ChangeNotifier {
  AppStore({
    required this.storage,
    required this.device,
    required this.reminders,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Storage storage;
  final Device device;
  final Reminders reminders;
  final DateTime Function() _clock;

  Profile profile = const Profile();
  bool started = false; // أكمل البيانات الأولى
  bool paused = false;
  bool remindersOn = false;
  List<PlanDay> plan = [...defaultPlan];
  Map<String, DayRecord> days = {};
  List<WeightEntry> weights = [];
  SensorState sensor = SensorState.unknown;

  /// التبويب المفتوح في الشاشة الرئيسية.
  int tab = 0;

  int? _lastTotal; // آخر قراءة خام من الحساس
  DateTime? _lastTotalAt;
  int _lastId = 0;
  StreamSubscription<int>? _stepsSub;
  Timer? _minute;
  Timer? _reminderDelay;

  // ---------- ما تقرؤه الشاشات ----------

  DateTime get clock => _clock();
  DayMoment get moment => momentOf(_clock(), profile);
  DayRecord get today => days[moment.key] ?? DayRecord(key: moment.key);
  int get todayIndex => weekIndex(moment.date);

  Coach get coach {
    final m = moment;
    return Coach(
      profile: profile,
      day: days[m.key] ?? DayRecord(key: m.key),
      now: m.minute,
      paused: paused,
    );
  }

  /// أيام هذا الأسبوع من السبت إلى الجمعة. اليوم الذي لا سجل له يساوي null.
  List<DayRecord?> get week {
    final start = weekStart(moment.date);
    return [for (var i = 0; i < 7; i++) days[dayKey(addDays(start, i))]];
  }

  // ---------- البداية ----------

  Future<void> load() async {
    final j = await storage.read();
    if (j != null) {
      profile = Profile.fromJson(j['profile']);
      started = j['started'];
      paused = j['paused'];
      remindersOn = j['remindersOn'];
      plan = [for (final p in j['plan'] as List) PlanDay.fromJson(p)];
      days = {
        for (final d in j['days'] as List)
          d['key'] as String: DayRecord.fromJson(d),
      };
      weights = [for (final w in j['weights'] as List) WeightEntry.fromJson(w)];
      _lastTotal = j['lastTotal'];
      _lastTotalAt = j['lastTotalAt'] == null
          ? null
          : DateTime.parse(j['lastTotalAt']);
    }
    // تتحرك الساعة والمنحنى كل دقيقة والتطبيق مفتوح.
    _minute = Timer.periodic(
      const Duration(minutes: 1),
      (_) => notifyListeners(),
    );
    if (started) await connectSensor();
    notifyListeners();
  }

  Map<String, dynamic> _toJson() => {
    'version': 1,
    'profile': profile.toJson(),
    'started': started,
    'paused': paused,
    'remindersOn': remindersOn,
    'plan': [for (final p in plan) p.toJson()],
    'days': [for (final d in days.values) d.toJson()],
    'weights': [for (final w in weights) w.toJson()],
    'lastTotal': _lastTotal,
    'lastTotalAt': _lastTotalAt?.toIso8601String(),
  };

  void _changed() {
    notifyListeners();
    unawaited(storage.write(_toJson()));
    // نجمع التغييرات المتتالية قبل إعادة جدولة التنبيهات.
    _reminderDelay?.cancel();
    _reminderDelay = Timer(const Duration(seconds: 2), refreshReminders);
  }

  String _newId() {
    final t = _clock().microsecondsSinceEpoch;
    _lastId = t > _lastId ? t : _lastId + 1;
    return '$_lastId';
  }

  /// يعدّل سجل اليوم ثم يثبّت نتيجته (الحرق والهدف).
  void _updateToday(DayRecord Function(DayRecord d, int minute) change) {
    final m = moment;
    final d = change(days[m.key] ?? DayRecord(key: m.key), m.minute);
    final c = Coach(profile: profile, day: d, now: m.minute);
    days[m.key] = d.copyWith(
      burn: c.burn,
      target: c.target,
      stepGoal: c.stepGoal,
    );
  }

  // ---------- البيانات والهدف ----------

  void setProfile(Profile p) {
    profile = p;
    if (started) _updateToday((d, _) => d);
    _changed();
  }

  /// أول فتح: يحفظ البيانات ويبدأ السجل من اليوم.
  void finishSetup() {
    started = true;
    _updateToday((d, _) => d);
    logWeight(profile.weight);
  }

  void setMood(Mood mood) {
    _updateToday((d, _) => d.copyWith(mood: mood));
    _changed();
  }

  void setPaused(bool v) {
    paused = v;
    _changed();
  }

  void setPlanDay(int i, PlanDay p) {
    plan = [...plan]..[i] = p;
    _changed();
  }

  void openTab(int i) {
    tab = i;
    notifyListeners();
  }

  // ---------- الوزن ----------

  /// قراءة واحدة لكل يوم. الثانية في اليوم نفسه تعدّل الأولى.
  void logWeight(double kg) {
    final key = moment.key;
    final old = weights.where((w) => w.day == key).firstOrNull;
    weights = [
      for (final w in weights)
        if (w.id != old?.id) w,
      WeightEntry(id: old?.id ?? _newId(), day: key, kg: kg),
    ];
    setProfile(profile.copyWith(weight: kg));
  }

  void deleteWeight(String id) {
    weights = [
      for (final w in weights)
        if (w.id != id) w,
    ];
    if (weights.isNotEmpty) {
      profile = profile.copyWith(weight: weights.last.kg);
      _updateToday((d, _) => d);
    }
    _changed();
  }

  // ---------- التمارين ----------

  /// يضيف جلسة منتهية ويرجعها.
  Session addSession({
    required String name,
    required Map<String, double> work,
    int steps = 0,
  }) {
    final s = Session(
      id: _newId(),
      name: name,
      at: moment.minute,
      work: Map.of(work),
      kcal: workBurn(profile, work),
      steps: steps,
    );
    _updateToday((d, _) => d.copyWith(sessions: [...d.sessions, s]));
    _changed();
    return s;
  }

  void deleteSession(String id) {
    _updateToday(
      (d, _) => d.copyWith(
        sessions: [
          for (final s in d.sessions)
            if (s.id != id) s,
        ],
      ),
    );
    _changed();
  }

  // ---------- الخطوات ----------

  Future<void> connectSensor({bool ask = false}) async {
    sensor = await device.stepSensor(ask: ask);
    if (sensor == SensorState.on) {
      _stepsSub ??= device.stepTotals.listen(
        onStepTotal,
        onError: (_) {
          sensor = SensorState.missing;
          _stepsSub?.cancel();
          _stepsSub = null;
          notifyListeners();
        },
      );
    }
    notifyListeners();
  }

  /// قراءة جديدة من الحساس. أول قراءة على الإطلاق نقطة بداية فقط.
  void onStepTotal(int total) {
    final now = _clock();
    final last = _lastTotal, lastAt = _lastTotalAt;
    _lastTotal = total;
    _lastTotalAt = now;
    if (last == null || lastAt == null) {
      _updateToday(
        (d, m) => d.copyWith(samples: [...d.samples, StepSample(m, 0)]),
      );
      return _changed();
    }
    final spread = spreadSteps(stepsBetween(last, total), lastAt, now, profile);
    final todayKey = moment.key;
    spread.forEach((key, n) {
      if (key == todayKey) {
        _updateToday((d, m) => d.copyWith(samples: _addSample(d, m, n)));
      } else {
        _addToPast(key, n);
      }
    });
    if (spread.isNotEmpty) _changed();
  }

  /// نحتفظ بقراءة كل خمس دقائق على الأقل، وهذا يكفي لرسم المنحنى.
  List<StepSample> _addSample(DayRecord d, int minute, int steps) {
    final list = [...d.samples];
    final total = d.sensorSteps + steps;
    if (list.length > 1 && minute - list[list.length - 2].at < 5) {
      list.removeLast();
    }
    return list..add(StepSample(minute, total));
  }

  void _addToPast(String key, int steps) {
    final d =
        days[key] ??
        DayRecord(
          key: key,
          target: baseTarget(profile),
          stepGoal: baseSteps(profile),
        );
    days[key] = d.copyWith(
      samples: [...d.samples, StepSample(profile.sleep, d.sensorSteps + steps)],
      burn: d.burn + stepsBurn(profile, steps),
    );
  }

  void addManualSteps(int count) {
    _updateToday(
      (d, m) => d.copyWith(
        manual: [
          ...d.manual,
          ManualSteps(id: _newId(), at: m, count: count),
        ],
      ),
    );
    _changed();
  }

  void deleteManualSteps(String id) {
    _updateToday(
      (d, _) => d.copyWith(
        manual: [
          for (final m in d.manual)
            if (m.id != id) m,
        ],
      ),
    );
    _changed();
  }

  // ---------- التنبيهات ----------

  Future<bool> setReminders(bool on) async {
    remindersOn = on && await reminders.askPermission();
    _changed();
    return remindersOn;
  }

  Future<void> refreshReminders() => reminders.replaceAll(buildReminders());

  /// تنبيهات اليوم حسب آخر قراءة، ثم تنبيهات عامة لستة أيام بعده.
  List<Reminder> buildReminders() {
    if (!remindersOn || paused || !started) return const [];
    final now = _clock(), m = moment, c = coach;
    final times = Coach.reminderTimes(profile);
    DateTime at(DateTime d, int minute) =>
        DateTime(d.year, d.month, d.day, 0, minute);
    final out = <Reminder>[];
    for (final t in times) {
      final when = at(m.date, t);
      if (!when.isAfter(now)) continue;
      final j = c.judge(t);
      // قد يمشي الشخص بعد آخر قراءة، فلا نذكر رقمًا ناقصًا قد يكون قديمًا.
      out.add(
        j.needsAction
            ? Reminder(
                when,
                t == times.last ? 'حرق اليوم غير مكتمل' : 'حان وقت الحركة',
                'هذا حسب آخر قراءة. افتح التطبيق لنحسب خطواتك ونقترح تمرينًا.',
              )
            : Reminder(when, j.title, j.body),
      );
    }
    for (var i = 1; i <= 6; i++) {
      final d = addDays(m.date, i);
      final (a, b, e) = (times[0], times[1], times[2]);
      out
        ..add(
          Reminder(
            at(d, a),
            'يومك بدأ للتو',
            'هدفك ${stepsText(baseSteps(profile))} و${minutesText(profile.goal.minutes)} تمرين.',
          ),
        )
        ..add(
          Reminder(at(d, b), 'منتصف اليوم', 'افتح التطبيق لترى أين وصل حرقك.'),
        )
        ..add(
          Reminder(at(d, e), 'مراجعة المساء', 'نحسب حرق يومك ونكمّل الناقص.'),
        );
    }
    return out;
  }

  @override
  void dispose() {
    _minute?.cancel();
    _reminderDelay?.cancel();
    _stepsSub?.cancel();
    super.dispose();
  }
}

/// يوصل [AppStore] إلى كل الشاشات.
class StoreScope extends InheritedNotifier<AppStore> {
  const StoreScope({super.key, required AppStore store, required super.child})
    : super(notifier: store);

  static AppStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;

  /// بدون إعادة رسم عند كل تغيير.
  static AppStore read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}
