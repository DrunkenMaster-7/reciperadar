import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/cooking.dart';
import '../models/favourites.dart';
import '../models/recipe.dart';
import '../services/cues.dart';
import '../theme/app_colors.dart';
import '../theme/app_space.dart';
import '../theme/app_type.dart';
import '../utils/format.dart';
import '../widgets/common/favourite_button.dart';
import '../widgets/common/reveal.dart';
import '../widgets/common/round_button.dart';
import '../widgets/cook/cooking_pot.dart';

/// Cook mode: the app stops being a page you read and starts cooking with you.
///
/// Three stages, each built around how people behave at a stove:
///
/// 1. Gather. Tap each ingredient and it drops into the pot. Collecting
///    everything first (mise en place) means no panic mid-recipe, and
///    putting in a little effort makes people value what they make
///    (the IKEA effect). Never compulsory: "Start cooking" always works.
/// 2. Cook. One step per screen in big type, readable from a metre away
///    with wet hands. One thing at a time keeps the load on memory low.
///    The flame and steam grow as you go, so the end feels closer with
///    every step (goal gradient). Steps that mention a time get a timer.
/// 3. Done. A finish moment, because people remember how an experience
///    ended more than its middle (peak-end rule).
///
/// Leaving is always one tap and never asks "are you sure": the step is
/// saved, and the recipe page offers to resume.
class CookScreen extends StatefulWidget {
  final Recipe recipe;
  final int number;
  final CookLog cookLog;
  final Favourites favourites;

  const CookScreen({
    super.key,
    required this.recipe,
    required this.number,
    required this.cookLog,
    required this.favourites,
  });

  /// Rises up from the bottom like a sheet being pulled over the page:
  /// you are stepping into a different mode, not just another page.
  static Route<void> route({
    required Recipe recipe,
    required int number,
    required CookLog cookLog,
    required Favourites favourites,
  }) {
    return PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 600),
      reverseTransitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, animation, secondaryAnimation) =>
          CookScreen(recipe: recipe, number: number, cookLog: cookLog, favourites: favourites),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curve = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
        return FadeTransition(
          opacity: curve,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.06), end: Offset.zero).animate(curve),
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<CookScreen> createState() => _CookScreenState();
}

class _CookScreenState extends State<CookScreen> {
  static const int _gather = -1;

  late final List<String> _steps = widget.recipe.steps;
  late int _stage = widget.cookLog.stoppedAt(widget.recipe) ?? _gather;
  int _direction = 1; // which way the stages slide
  final Set<int> _gathered = {};
  int _drops = 0;
  final FocusNode _keys = FocusNode();

  // One kitchen timer at a time. It keeps running when you move on to the
  // next step, and the top bar shows it everywhere.
  int? _timerStep;
  Duration _timerTotal = Duration.zero;
  Duration _timerLeft = Duration.zero;
  Timer? _ticker;

  int get _doneStage => _steps.length;
  bool get _timerRunning => _ticker != null;
  bool get _timerFinished => _timerStep != null && _timerLeft == Duration.zero;

  @override
  void initState() {
    super.initState();
    if (_stage > _gather) _gathered.addAll(List.generate(widget.recipe.ingredients.length, (i) => i));
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _keys.dispose();
    super.dispose();
  }

  // --- Moving between stages -------------------------------------------------

  void _goTo(int stage) {
    if (stage < _gather || stage > _doneStage || stage == _stage) return;
    setState(() {
      _direction = stage > _stage ? 1 : -1;
      _stage = stage;
    });
    if (stage == _doneStage) {
      Cues.enter();
      HapticFeedback.heavyImpact();
      widget.cookLog.finish(widget.recipe);
    } else {
      if (stage > _gather) {
        Cues.enter();
      } else {
        Cues.back();
      }
      widget.cookLog.saveProgress(widget.recipe, stage);
    }
  }

  void _next() => _goTo(_stage + 1);
  void _back() => _goTo(_stage - 1);

  void _close() {
    Cues.back();
    Navigator.of(context).maybePop();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowRight) {
      _next();
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      _back();
    } else if (key == LogicalKeyboardKey.escape) {
      _close();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  // --- Gathering -------------------------------------------------------------

  void _toggleIngredient(int index) {
    setState(() {
      if (_gathered.remove(index)) return;
      _gathered.add(index);
      _drops++;
    });
    Cues.tap();
  }

  void _gatherAll() {
    setState(() {
      _gathered.addAll(List.generate(widget.recipe.ingredients.length, (i) => i));
      _drops++;
    });
    Cues.toggle();
  }

  // --- The timer -------------------------------------------------------------

  void _startTimer(int step, Duration duration) {
    _ticker?.cancel();
    setState(() {
      _timerStep = step;
      _timerTotal = duration;
      _timerLeft = duration;
    });
    _resumeTimer();
  }

  void _resumeTimer() {
    Cues.toggle();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _timerLeft -= const Duration(seconds: 1));
      if (_timerLeft <= Duration.zero) {
        _ticker?.cancel();
        _ticker = null;
        setState(() => _timerLeft = Duration.zero);
        Cues.enter();
        HapticFeedback.heavyImpact();
      }
    });
    setState(() {});
  }

  void _pauseTimer() {
    Cues.toggle();
    _ticker?.cancel();
    setState(() => _ticker = null);
  }

  void _clearTimer() {
    Cues.back();
    _ticker?.cancel();
    setState(() {
      _ticker = null;
      _timerStep = null;
    });
  }

  // --- Layout ----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final colour = AppColors.forPlanet(widget.recipe.group);
    final ingredients = widget.recipe.ingredients;
    final fill = ingredients.isEmpty ? 1.0 : _gathered.length / ingredients.length;
    final heat = _stage == _gather ? 0.0 : (_stage + 1) / (_steps.length + 1);

    return Focus(
      focusNode: _keys,
      autofocus: true,
      onKeyEvent: _onKey,
      child: Scaffold(
        backgroundColor: AppColors.nightInk,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) {
              final wide = c.maxWidth >= 900;
              CookingPot pot(double size) => CookingPot(
                    size: size,
                    fill: fill,
                    heat: heat,
                    drops: _drops,
                    colour: colour,
                    done: _stage == _doneStage,
                  );

              final topBar = _TopBar(
                recipe: widget.recipe,
                number: widget.number,
                timerLeft: _timerStep == null ? null : _timerLeft,
                timerRunning: _timerRunning,
                timerFinished: _timerFinished,
                onTimerTap: _timerStep == null ? null : () => _goTo(_timerStep!),
                onClose: _close,
              );
              final progress = _Progress(stage: _stage, steps: _steps.length, onTap: _goTo);

              final stage = _StageSwitcher(
                stageKey: _stage,
                direction: _direction,
                child: _stageBody(wide),
              );

              if (wide) {
                // Never wider than its half of the screen, never taller than 62% of it.
                final potSize = (c.maxHeight * 0.62).clamp(220.0, 460.0).clamp(0.0, c.maxWidth * 5 / 11 * 0.85);
                return Column(
                  children: [
                    _Padded(child: topBar),
                    _Padded(child: progress),
                    Expanded(
                      child: Row(
                        children: [
                          // The pot gets its own stage on the left.
                          Expanded(
                            flex: 5,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                pot(potSize),
                                if (_stage == _doneStage) SpiceBurst(size: potSize * 1.5),
                              ],
                            ),
                          ),
                          Expanded(flex: 6, child: stage),
                        ],
                      ),
                    ),
                  ],
                );
              }

              // Phones: the pot shrinks, and disappears on very short screens
              // (a phone on its side) so the step text never gets squeezed.
              final showPot = c.maxHeight >= 560;
              final potSize = (c.maxHeight * 0.24).clamp(120.0, 200.0);
              return Column(
                children: [
                  _Padded(child: topBar),
                  _Padded(child: progress),
                  if (showPot)
                    SizedBox(
                      height: potSize,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          pot(potSize),
                          // Kept inside the pot's own box, so no speck ever crosses the text.
                          if (_stage == _doneStage) SpiceBurst(size: potSize),
                        ],
                      ),
                    ),
                  Expanded(child: stage),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _stageBody(bool wide) {
    if (_stage == _gather) {
      return _GatherStage(
        ingredients: widget.recipe.ingredients,
        gathered: _gathered,
        wide: wide,
        onToggle: _toggleIngredient,
        onGatherAll: _gatherAll,
        onStart: _next,
      );
    }
    if (_stage == _doneStage) {
      return _DoneStage(
        recipe: widget.recipe,
        times: widget.cookLog.timesCooked(widget.recipe),
        favourites: widget.favourites,
        wide: wide,
        onAgain: () => _goTo(0),
        onClose: _close,
      );
    }
    final step = _steps[_stage];
    final duration = timerIn(step);
    return _StepStage(
      index: _stage,
      total: _steps.length,
      text: step,
      wide: wide,
      timer: duration == null
          ? null
          : _TimerPanel(
              duration: duration,
              mine: _timerStep == _stage,
              left: _timerLeft,
              total: _timerTotal,
              running: _timerRunning,
              onStart: () => _startTimer(_stage, duration),
              onPause: _pauseTimer,
              onResume: _resumeTimer,
              onClear: _clearTimer,
            ),
      onBack: _back,
      onNext: _next,
    );
  }
}

/// Side padding that matches the rest of the app.
class _Padded extends StatelessWidget {
  final Widget child;

  const _Padded({required this.child});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= AppSpace.wideBreakpoint;
    return Padding(padding: EdgeInsets.symmetric(horizontal: AppSpace.gutter(wide)), child: child);
  }
}

/// Slides each stage in from the side you are moving towards, like turning
/// a page, so forward and back feel physically different.
class _StageSwitcher extends StatelessWidget {
  final int stageKey;
  final int direction;
  final Widget child;

  const _StageSwitcher({required this.stageKey, required this.direction, required this.child});

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: still ? Duration.zero : const Duration(milliseconds: 460),
      // The old stage leaves completely before the new one arrives,
      // so two stages' text never sit on top of each other.
      switchInCurve: const Interval(0.45, 1, curve: Curves.easeOutCubic),
      switchOutCurve: const Interval(0.45, 1, curve: Curves.easeInCubic),
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) {
        final incoming = child.key == ValueKey(stageKey);
        final from = Offset(0.12 * direction * (incoming ? 1 : -1), 0);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(begin: from, end: Offset.zero).animate(animation),
            child: child,
          ),
        );
      },
      child: KeyedSubtree(key: ValueKey(stageKey), child: child),
    );
  }
}

// --- Top bar and progress ------------------------------------------------------

class _TopBar extends StatelessWidget {
  final Recipe recipe;
  final int number;
  final Duration? timerLeft;
  final bool timerRunning;
  final bool timerFinished;
  final VoidCallback? onTimerTap;
  final VoidCallback onClose;

  const _TopBar({
    required this.recipe,
    required this.number,
    required this.timerLeft,
    required this.timerRunning,
    required this.timerFinished,
    required this.onTimerTap,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final left = timerLeft;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: Row(
        children: [
          RoundButton(icon: Icons.close, label: 'Leave cook mode', onTap: onClose),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  MediaQuery.sizeOf(context).width < 400 ? '№ ${twoDigits(number)}' : 'COOKING  ·  № ${twoDigits(number)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.label.copyWith(color: AppColors.saffron),
                ),
                const SizedBox(height: 2),
                Text(
                  recipe.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.title.copyWith(fontSize: 17),
                ),
              ],
            ),
          ),
          if (left != null) ...[
            const SizedBox(width: AppSpace.sm),
            _TimerPill(left: left, running: timerRunning, finished: timerFinished, onTap: onTimerTap),
          ],
          const SizedBox(width: AppSpace.sm),
          const SoundToggle(),
        ],
      ),
    );
  }
}

/// The running timer, visible from every step. Tapping it goes back to the
/// step it belongs to. It pulses when time is up.
class _TimerPill extends StatelessWidget {
  final Duration left;
  final bool running;
  final bool finished;
  final VoidCallback? onTap;

  const _TimerPill({required this.left, required this.running, required this.finished, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final pill = Material(
      color: finished ? AppColors.saffron : Colors.transparent,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppColors.saffron),
        borderRadius: BorderRadius.circular(22),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  finished ? Icons.notifications_active_outlined : Icons.timer_outlined,
                  size: 16,
                  color: finished ? AppColors.ink : AppColors.saffron,
                ),
                const SizedBox(width: 6),
                Text(
                  finished ? 'DONE' : clock(left),
                  style: AppType.label.copyWith(
                    color: finished ? AppColors.ink : AppColors.cream,
                    letterSpacing: 0.5,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Semantics(
      label: finished ? 'Timer done' : 'Timer, ${clock(left)} left${running ? '' : ', paused'}',
      button: true,
      child: finished && !MediaQuery.disableAnimationsOf(context) ? _Pulse(child: pill) : pill,
    );
  }
}

class _Pulse extends StatefulWidget {
  final Widget child;

  const _Pulse({required this.child});

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _beat = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween(begin: 1.0, end: 1.08).animate(CurvedAnimation(parent: _beat, curve: Curves.easeInOut)),
      child: widget.child,
    );
  }
}

/// One thin segment per stage, like a set of stories: gather, then each
/// step. Tapping a segment jumps there, for cooks who know the dish.
class _Progress extends StatelessWidget {
  final int stage;
  final int steps;
  final ValueChanged<int> onTap;

  const _Progress({required this.stage, required this.steps, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: stage < 0 ? 'Gathering ingredients' : 'Step ${stage + 1} of $steps',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
        child: Row(
          children: [
            for (var i = -1; i < steps; i++) ...[
              if (i > -1) const SizedBox(width: 4),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(i),
                  child: Padding(
                    // A taller invisible area makes the thin bars easy to hit.
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOutCubic,
                      height: i == stage ? 5 : 3,
                      decoration: BoxDecoration(
                        color: i < stage
                            ? AppColors.saffron
                            : i == stage
                                ? AppColors.cream
                                : AppColors.hairline,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// --- Stage 1: gather -------------------------------------------------------------

class _GatherStage extends StatelessWidget {
  final List<String> ingredients;
  final Set<int> gathered;
  final bool wide;
  final ValueChanged<int> onToggle;
  final VoidCallback onGatherAll;
  final VoidCallback onStart;

  const _GatherStage({
    required this.ingredients,
    required this.gathered,
    required this.wide,
    required this.onToggle,
    required this.onGatherAll,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    final all = gathered.length == ingredients.length;
    final left = ingredients.length - gathered.length;
    final size = wide ? 56.0 : 34.0;

    return _StageFrame(
      wide: wide,
      body: [
        Reveal(
          child: Text(
            'GATHER  ·  ${twoDigits(gathered.length)} OF ${twoDigits(ingredients.length)} IN THE POT',
            style: AppType.label.copyWith(color: AppColors.saffron),
          ),
        ),
        const SizedBox(height: AppSpace.md),
        Reveal(
          delay: const Duration(milliseconds: 80),
          child: Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'First, gather\n'),
                TextSpan(text: 'what you need.', style: AppType.headlineItalic.copyWith(fontSize: size)),
              ],
            ),
            style: AppType.headline.copyWith(fontSize: size, height: 1.05),
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        Reveal(
          delay: const Duration(milliseconds: 140),
          child: Text(
            'Tap each one as you set it out. Everything in reach before the heat goes on.',
            style: AppType.body.copyWith(color: AppColors.muted, fontSize: 16),
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        for (var i = 0; i < ingredients.length; i++)
          Reveal(
            delay: Duration(milliseconds: (180 + i * 35).clamp(0, 700)),
            child: _GatherRow(text: ingredients[i], checked: gathered.contains(i), onTap: () => onToggle(i)),
          ),
      ],
      actions: [
        if (!all)
          Expanded(child: _ActionButton(label: 'I have everything', onTap: onGatherAll)),
        if (!all) const SizedBox(width: AppSpace.md),
        Expanded(
          child: _ActionButton(
            label: all ? 'Start cooking' : 'Start ($left left)',
            primary: true,
            onTap: onStart,
          ),
        ),
      ],
    );
  }
}

class _GatherRow extends StatelessWidget {
  final String text;
  final bool checked;
  final VoidCallback onTap;

  const _GatherRow({required this.text, required this.checked, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final split = text.lastIndexOf(', ');
    final name = split == -1 ? text : text.substring(0, split);
    final quantity = split == -1 ? '' : text.substring(split + 2);

    return MergeSemantics(
      child: Semantics(
      checked: checked,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpace.xs),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutBack,
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: checked ? AppColors.saffron : Colors.transparent,
                    border: Border.all(color: checked ? AppColors.saffron : AppColors.muted, width: 1.5),
                  ),
                  child: AnimatedScale(
                    scale: checked ? 1 : 0,
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutBack,
                    child: const Icon(Icons.check, size: 16, color: AppColors.ink),
                  ),
                ),
                const SizedBox(width: AppSpace.lg),
                Expanded(
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 260),
                    style: AppType.body.copyWith(
                      height: 1.3,
                      color: checked ? AppColors.muted : AppColors.cream,
                      decoration: checked ? TextDecoration.lineThrough : TextDecoration.none,
                      decorationColor: AppColors.muted,
                    ),
                    child: Text(name),
                  ),
                ),
                if (quantity.isNotEmpty) ...[
                  const SizedBox(width: AppSpace.md),
                  Flexible(
                    child: Text(quantity, textAlign: TextAlign.end, style: AppType.quantity),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}

// --- Stage 2: one step -----------------------------------------------------------

class _StepStage extends StatelessWidget {
  final int index;
  final int total;
  final String text;
  final bool wide;
  final Widget? timer;
  final VoidCallback onBack;
  final VoidCallback onNext;

  const _StepStage({
    required this.index,
    required this.total,
    required this.text,
    required this.wide,
    required this.timer,
    required this.onBack,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    // Step text: big enough to read from the stove, smaller on tiny phones.
    final textSize = wide ? 34.0 : (width < 360 ? 22.0 : 26.0);
    final last = index == total - 1;
    final timer = this.timer;

    return _StageFrame(
      wide: wide,
      body: [
        Reveal(
          child: Text(
            last ? 'LAST STEP' : 'STEP ${twoDigits(index + 1)} OF ${twoDigits(total)}',
            style: AppType.label.copyWith(color: AppColors.saffron),
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        Reveal(
          delay: const Duration(milliseconds: 60),
          child: Text(
            twoDigits(index + 1),
            style: AppType.headlineItalic.copyWith(fontSize: wide ? 120 : 72, height: 1),
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        Reveal(
          delay: const Duration(milliseconds: 120),
          child: Text(text, style: AppType.body.copyWith(fontFamily: AppType.display, fontSize: textSize, height: 1.3)),
        ),
        if (timer != null) ...[
          const SizedBox(height: AppSpace.xl),
          Reveal(delay: const Duration(milliseconds: 200), child: timer),
        ],
        if (index == 0) ...[
          const SizedBox(height: AppSpace.xl),
          Text(wide ? 'USE ← AND → TO MOVE BETWEEN STEPS' : 'TAP NEXT WHEN THIS STEP IS DONE', style: AppType.label),
        ],
      ],
      actions: [
        Expanded(child: _ActionButton(label: index == 0 ? 'Ingredients' : 'Back', onTap: onBack)),
        const SizedBox(width: AppSpace.md),
        Expanded(
          flex: 2,
          child: _ActionButton(label: last ? 'Finish' : 'Next step', primary: true, onTap: onNext),
        ),
      ],
    );
  }
}

/// A kitchen timer for a step that mentions a time. A ring empties as the
/// time runs down, so the remaining time is readable without reading.
class _TimerPanel extends StatelessWidget {
  final Duration duration;
  final bool mine; // this step owns the running timer
  final Duration left;
  final Duration total;
  final bool running;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onClear;

  const _TimerPanel({
    required this.duration,
    required this.mine,
    required this.left,
    required this.total,
    required this.running,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final shown = mine ? left : duration;
    final fraction = !mine || total.inSeconds == 0 ? 1.0 : left.inSeconds / total.inSeconds;
    final finished = mine && left == Duration.zero;

    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.hairline),
        borderRadius: BorderRadius.circular(AppSpace.sm),
        color: AppColors.cream.withValues(alpha: 0.03),
      ),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 64,
            child: Stack(
              alignment: Alignment.center,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(end: fraction),
                  duration: const Duration(milliseconds: 900),
                  builder: (context, value, _) => CircularProgressIndicator(
                    value: value,
                    strokeWidth: 3,
                    color: finished ? AppColors.cream : AppColors.saffron,
                    backgroundColor: AppColors.hairline,
                  ),
                ),
                Icon(
                  finished ? Icons.notifications_active_outlined : Icons.timer_outlined,
                  size: 22,
                  color: AppColors.cream,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  finished ? 'Time is up' : clock(shown),
                  style: AppType.headline.copyWith(
                    fontSize: 32,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                Wrap(
                  spacing: AppSpace.sm,
                  runSpacing: AppSpace.sm,
                  children: [
                    if (!mine) _SmallButton(label: 'Start timer', onTap: onStart),
                    if (mine && running) _SmallButton(label: 'Pause', onTap: onPause),
                    if (mine && !running && !finished) _SmallButton(label: 'Resume', onTap: onResume),
                    if (mine) _SmallButton(label: finished ? 'Dismiss' : 'Reset', onTap: onClear),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Stage 3: done ---------------------------------------------------------------

class _DoneStage extends StatelessWidget {
  final Recipe recipe;
  final int times;
  final Favourites favourites;
  final bool wide;
  final VoidCallback onAgain;
  final VoidCallback onClose;

  const _DoneStage({
    required this.recipe,
    required this.times,
    required this.favourites,
    required this.wide,
    required this.onAgain,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final size = wide ? 64.0 : 40.0;
    return _StageFrame(
      wide: wide,
      body: [
        Reveal(
          child: Text(
            times <= 1 ? 'FIRST TIME COOKED' : 'COOKED ${twoDigits(times)} TIMES',
            style: AppType.label.copyWith(color: AppColors.saffron),
          ),
        ),
        const SizedBox(height: AppSpace.md),
        Reveal(
          delay: const Duration(milliseconds: 100),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${recipe.name}\n'),
                TextSpan(text: 'is ready.', style: AppType.headlineItalic.copyWith(fontSize: size)),
              ],
            ),
            style: AppType.headline.copyWith(fontSize: size, height: 1.05),
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        Reveal(
          delay: const Duration(milliseconds: 220),
          child: Text(
            'You made this. Plate it, sit down, and eat it slowly.',
            style: AppType.body.copyWith(color: AppColors.muted),
          ),
        ),
        const SizedBox(height: AppSpace.xl),
        Reveal(
          delay: const Duration(milliseconds: 320),
          child: Row(
            children: [
              FavouriteButton(recipe: recipe, favourites: favourites),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: ListenableBuilder(
                  listenable: favourites,
                  builder: (context, _) => Text(
                    favourites.contains(recipe) ? 'On your shelf' : 'Keep it on your shelf',
                    style: AppType.label.copyWith(color: AppColors.cream),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
      actions: [
        Expanded(child: _ActionButton(label: 'Cook again', onTap: onAgain)),
        const SizedBox(width: AppSpace.md),
        Expanded(flex: 2, child: _ActionButton(label: 'Back to recipe', primary: true, onTap: onClose)),
      ],
    );
  }
}

// --- Shared pieces ---------------------------------------------------------------

/// Scrollable content above a fixed row of actions. The actions always stay
/// on screen; the content scrolls instead of ever overflowing.
class _StageFrame extends StatelessWidget {
  final bool wide;
  final List<Widget> body;
  final List<Widget> actions;

  const _StageFrame({required this.wide, required this.body, required this.actions});

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpace.gutter(MediaQuery.sizeOf(context).width >= AppSpace.wideBreakpoint);
    final pad = EdgeInsets.fromLTRB(wide ? AppSpace.xl : gutter, AppSpace.md, gutter, 0);

    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: pad.copyWith(bottom: AppSpace.xl),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: body),
              ),
            ),
            Container(
              padding: pad.copyWith(top: AppSpace.md, bottom: AppSpace.lg),
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.hairline))),
              child: Row(children: actions),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final bool primary;
  final VoidCallback onTap;

  const _ActionButton({required this.label, required this.onTap, this.primary = false});

  @override
  Widget build(BuildContext context) {
    final style = AppType.label.copyWith(
      color: primary ? AppColors.ink : AppColors.cream,
      fontWeight: FontWeight.w600,
    );
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpace.sm));
    const size = Size(44, 56);
    final child = FittedBox(fit: BoxFit.scaleDown, child: Text(label.toUpperCase(), style: style, maxLines: 1));

    return primary
        ? FilledButton(
            onPressed: onTap,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.saffron,
              minimumSize: size,
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
              shape: shape,
            ),
            child: child,
          )
        : OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              minimumSize: size,
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
              side: const BorderSide(color: AppColors.hairline),
              foregroundColor: AppColors.cream,
              shape: shape,
            ),
            child: child,
          );
  }
}

class _SmallButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _SmallButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(44, 40),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
        side: const BorderSide(color: AppColors.saffron),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpace.xs)),
      ),
      child: Text(label.toUpperCase(), style: AppType.label.copyWith(color: AppColors.saffron)),
    );
  }
}
