import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/clock.dart';
import '../../core/nutrition.dart';
import '../../core/theme.dart';
import '../../data/api.dart';
import '../../data/providers.dart';
import '../../widgets/widgets.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _steps = 4;
  int _step = 0;
  bool _busy = false;
  String? _error;
  Map<String, dynamic>? _result; // set after POST /onboarding

  final _name = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _mealKcal = TextEditingController();
  final _budget = TextEditingController();
  String _sex = 'male';
  DateTime? _dob;
  String _activity = 'moderate';
  String _goal = 'lean_bulk';

  @override
  void dispose() {
    for (final c in [_name, _height, _weight, _mealKcal, _budget]) {
      c.dispose();
    }
    super.dispose();
  }

  double? _num(TextEditingController c) => double.tryParse(c.text.trim());

  String? _validate() {
    switch (_step) {
      case 0:
        if (_dob == null) return 'Pick your date of birth';
        final age = Ist.now().difference(_dob!).inDays ~/ 365;
        if (age < 16 || age > 80) return 'This app is built for ages 16–80';
      case 1:
        final h = _num(_height), w = _num(_weight);
        if (h == null || h < 120 || h > 230) return 'Height should be 120–230 cm';
        if (w == null || w < 30 || w > 200) return 'Weight should be 30–200 kg';
      case 3:
        final m = _num(_mealKcal);
        if (_mealKcal.text.isNotEmpty && (m == null || m < 100 || m > 2000)) return 'Meal size should be 100–2000 kcal';
    }
    return null;
  }

  Future<void> _next() async {
    final err = _validate();
    setState(() => _error = err);
    if (err != null) return;
    if (_step < _steps - 1) {
      setState(() => _step++);
      return;
    }
    await _submit();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      final res = await ref.read(repoProvider).onboard({
        if (_name.text.trim().isNotEmpty) 'name': _name.text.trim(),
        'sex': _sex,
        'dob': Ist.date(_dob!),
        'height_cm': _num(_height),
        'weight_kg': _num(_weight),
        'activity_level': _activity,
        'goal': _goal,
        if (_mealKcal.text.isNotEmpty) 'comfortable_meal_kcal': _num(_mealKcal)!.round(),
        if (_budget.text.isNotEmpty) 'daily_budget_inr': int.parse(_budget.text),
      });
      setState(() => _result = res);
    } on ApiException catch (e) {
      if (e.status == 409) {
        await ref.read(sessionProvider.notifier).adoptExistingProfile();
        return;
      }
      setState(() => _error = e.isOffline ? 'You need to be online to set up your targets.' : e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_result != null) return _TargetsReveal(result: _result!);
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: _step == 0
            ? null
            : IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => setState(() => _step--)),
        title: Text('Step ${_step + 1} of $_steps', style: t.bodySmall),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: pagePadding(context, top: 0, bottom: 0),
              child: Row(
                children: [
                  for (var i = 0; i < _steps; i++)
                    Expanded(
                      child: Container(
                        height: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: i <= _step ? BColors.lime : BColors.surfaceHigh,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                key: ValueKey(_step), // each step starts scrolled to the top
                padding: pagePadding(context, top: 28),
                children: [
                  ...switch (_step) {
                    0 => _aboutYou(t),
                    1 => _body(t),
                    2 => _lifestyle(t),
                    _ => _appetite(t),
                  },
                ],
              ),
            ),
            Padding(
              padding: pagePadding(context, top: 0, bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(_error!, style: const TextStyle(color: BColors.danger)),
                    ),
                  FilledButton(
                    onPressed: _busy ? null : _next,
                    child: _busy
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: BColors.limeInk),
                          )
                        : Text(_step == _steps - 1 ? 'Calculate my targets' : 'Continue'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _title(TextTheme t, String title, String sub) => [
    Text(title, style: t.headlineMedium),
    const SizedBox(height: 8),
    Text(sub, style: t.bodyMedium?.copyWith(color: BColors.muted)),
    const SizedBox(height: 28),
  ];

  Widget _label(String s) => Padding(
    padding: const EdgeInsets.only(bottom: 10, top: 6),
    child: Text(s, style: const TextStyle(fontWeight: FontWeight.w600)),
  );

  Widget _choices(List<(String, String)> options, String value, ValueChanged<String> onPick) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final (v, label) in options)
        Pill(label, tone: v == value ? PillTone.lime : PillTone.outline, onTap: () => setState(() => onPick(v))),
    ],
  );

  List<Widget> _aboutYou(TextTheme t) => [
    ..._title(t, 'About you', 'Used to estimate how much energy your body burns at rest.'),
    _label('Name (optional)'),
    TextField(
      controller: _name,
      textCapitalization: TextCapitalization.words,
      decoration: const InputDecoration(hintText: 'e.g. Pritam'),
    ),
    const SizedBox(height: 18),
    _label('Sex'),
    _choices(const [('male', 'Male'), ('female', 'Female')], _sex, (v) => _sex = v),
    const SizedBox(height: 18),
    _label('Date of birth'),
    BCard(
      color: BColors.surfaceHigh,
      onTap: () async {
        final now = Ist.now();
        final d = await showDatePicker(
          context: context,
          initialDate: _dob ?? DateTime(now.year - 25),
          firstDate: DateTime(now.year - 80),
          lastDate: DateTime(now.year - 16, now.month, now.day),
        );
        if (d != null) setState(() => _dob = DateTime.utc(d.year, d.month, d.day));
      },
      child: Row(
        children: [
          const Icon(Icons.cake_outlined, color: BColors.muted, size: 20),
          const SizedBox(width: 12),
          Text(
            _dob == null ? 'Select date' : DateFormat('d MMM yyyy').format(_dob!),
            style: TextStyle(color: _dob == null ? BColors.muted : BColors.text),
          ),
        ],
      ),
    ),
  ];

  List<Widget> _body(TextTheme t) => [
    ..._title(t, 'Your body today', 'We start from where you are. Weekly weigh-ins adjust things later.'),
    _label('Height'),
    _numField(_height, 'cm', '178', key: const Key('height')),
    const SizedBox(height: 18),
    _label('Weight'),
    _numField(_weight, 'kg', '64', decimal: true, key: const Key('weight')),
  ];

  List<Widget> _lifestyle(TextTheme t) => [
    ..._title(t, 'Training & goal', 'Pick what is true most weeks, not your best week.'),
    _label('Activity'),
    for (final (v, title, sub) in const [
      ('light', 'Light', 'Desk job, train 2–3 days'),
      ('moderate', 'Moderate', 'Train 3–5 days, some walking'),
      ('high', 'High', 'Train 6 days or physical job'),
    ])
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _OptionCard(
          title: title,
          sub: sub,
          selected: _activity == v,
          onTap: () => setState(() => _activity = v),
        ),
      ),
    const SizedBox(height: 8),
    _label('Goal'),
    _OptionCard(
      title: 'Lean bulk',
      sub: '+300 kcal a day. Aim ~0.25 kg gain a week.',
      selected: _goal == 'lean_bulk',
      onTap: () => setState(() => _goal = 'lean_bulk'),
    ),
    const SizedBox(height: 10),
    _OptionCard(
      title: 'Recomp',
      sub: '+100 kcal a day. Build muscle, hold weight.',
      selected: _goal == 'recomp',
      onTap: () => setState(() => _goal = 'recomp'),
    ),
  ];

  List<Widget> _appetite(TextTheme t) => [
    ..._title(t, 'Your appetite', 'Optional. Helps us suggest meals you can actually finish.'),
    _label('A meal I can finish comfortably'),
    _numField(_mealKcal, 'kcal', '500'),
    const SizedBox(height: 6),
    Text('Not sure? A plate of dal-rice with a roti is roughly 500 kcal.', style: t.bodySmall),
    const SizedBox(height: 18),
    _label('Daily food budget'),
    _numField(_budget, '₹', '300'),
  ];

  Widget _numField(TextEditingController c, String suffix, String hint, {bool decimal = false, Key? key}) => TextField(
    key: key,
    controller: c,
    keyboardType: TextInputType.numberWithOptions(decimal: decimal),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(decimal ? r'[0-9.]' : r'[0-9]'))],
    decoration: InputDecoration(hintText: hint, suffixText: suffix),
  );
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({required this.title, required this.sub, required this.selected, required this.onTap});
  final String title, sub;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 150),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(BRadius.card),
      border: Border.all(color: selected ? BColors.lime : Colors.transparent, width: 1.4),
    ),
    child: BCard(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 3),
                Text(sub, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Icon(
            selected ? Icons.radio_button_checked : Icons.radio_button_off,
            color: selected ? BColors.lime : BColors.muted,
          ),
        ],
      ),
    ),
  );
}

/// Shown once after onboarding: the numbers we worked out, and why.
class _TargetsReveal extends ConsumerWidget {
  const _TargetsReveal({required this.result});
  final Map<String, dynamic> result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final targets = Targets.fromJson(result['targets'] as Map<String, dynamic>);
    final calc = (result['calc'] as Map?) ?? const {};
    final bmr = asInt(calc['bmr']), tdee = asInt(calc['tdee']);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: pagePadding(context, top: 24),
          children: [
            const SizedBox(height: 12),
            Text('Your daily targets', style: t.headlineMedium),
            const SizedBox(height: 6),
            Text('Hit these most days and the scale moves.', style: t.bodyMedium?.copyWith(color: BColors.muted)),
            const SizedBox(height: 28),
            Center(
              child: RingGauge(
                progress: 1,
                size: (MediaQuery.sizeOf(context).width * 0.5).clamp(150.0, 200.0),
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${targets.kcal}', style: t.headlineMedium?.copyWith(fontSize: 40)),
                    Text('kcal / day', style: t.bodySmall),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            TileRow(
              gap: 10,
              children: [
                StatTile(value: '${targets.protein}g', label: 'Protein'),
                StatTile(value: '${targets.carbs}g', label: 'Carbs'),
                StatTile(value: '${targets.fat}g', label: 'Fat'),
              ],
            ),
            const SizedBox(height: 16),
            if (bmr > 0)
              BCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('How we got here', style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    _line('Body at rest (BMR)', '$bmr kcal'),
                    _line('With your activity (TDEE)', '$tdee kcal'),
                    _line('Surplus to grow', '+${targets.kcal - tdee} kcal'),
                  ],
                ),
              ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: () => ref.read(sessionProvider.notifier).onboarded(),
              child: const Text('Start logging'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(String a, String b) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(a, style: const TextStyle(color: BColors.muted)),
        ),
        const SizedBox(width: 8),
        Text(b, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );
}
