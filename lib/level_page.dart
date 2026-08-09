import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'about_page.dart';
import 'bubble_level_painter.dart';
import 'history_page.dart';
import 'horizon_level_painter.dart';
import 'l10n/app_localizations.dart';
import 'locale_controller.dart';
import 'measurement.dart';
import 'tube_level_painter.dart';

class LevelPage extends StatefulWidget {
  const LevelPage({super.key});

  @override
  State<LevelPage> createState() => _LevelPageState();
}

class _LevelPageState extends State<LevelPage> {
  // Accélération de la pesanteur (m/s²).
  static const double _g = 9.80665;
  // Inclinaison (°) pour laquelle la bulle atteint le bord de l'œil-de-bœuf.
  static const double _maxTiltDeg = 40;
  // Écart (°) pour lequel la bulle atteint le bout de la fiole.
  static const double _maxEdgeDeg = 20;
  // En deçà de cet écart, la surface est considérée de niveau.
  static const double _levelThresholdDeg = 0.4;
  // Écart (°) à partir duquel la couleur commence à virer au vert.
  static const double _greenStartDeg = 3;
  // Coefficient du filtre passe-bas (0..1). Plus petit = plus lisse/plus lent.
  static const double _alpha = 0.18;
  // Hystérésis de bascule à plat <-> tranche (inclinaison de l'axe z, en °).
  static const double _edgeEnterDeg = 55;
  static const double _edgeExitDeg = 40;

  StreamSubscription<AccelerometerEvent>? _sub;

  // Composantes de la pesanteur lissées par le filtre passe-bas.
  double _fx = 0, _fy = 0, _fz = _g;
  bool _hasReading = false;

  // Calibration : à plat (x, y), niveau (tranche), aplomb.
  double _offX = 0, _offY = 0, _offLevel = 0, _offPlumb = 0;

  bool _edgeMode = false; // false = à plat, true = sur la tranche
  bool _edgeVertical = false; // en mode tranche : false = niveau, true = aplomb
  double _dev = 0; // écart calibré actif en mode tranche
  bool _isLevel = false;
  bool _held = false; // fige l'affichage
  bool _visible = true; // faux quand un menu est ouvert (stoppe les rebuilds)

  @override
  void initState() {
    super.initState();
    _sub = accelerometerEventStream(
      samplingPeriod: const Duration(milliseconds: 20),
    ).listen(_onData);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _onData(AccelerometerEvent e) {
    if (_held || !_visible) return;

    final double nx, ny, nz;
    if (!_hasReading) {
      nx = e.x;
      ny = e.y;
      nz = e.z;
    } else {
      nx = _fx + _alpha * (e.x - _fx);
      ny = _fy + _alpha * (e.y - _fy);
      nz = _fz + _alpha * (e.z - _fz);
    }

    // Pose : inclinaison de l'axe z par rapport à la verticale.
    // ~0° à plat, ~90° sur la tranche.
    final double planar = math.sqrt(nx * nx + ny * ny);
    final double tiltFromFlat = math.atan2(planar, nz.abs()) * 180 / math.pi;
    bool edge = _edgeMode;
    if (!edge && tiltFromFlat > _edgeEnterDeg) {
      edge = true;
    } else if (edge && tiltFromFlat < _edgeExitDeg) {
      edge = false;
    }

    // Écart mesuré en mode tranche selon le sous-mode choisi.
    final double dev;
    if (_edgeVertical) {
      // Aplomb : basculement avant/arrière du plan de l'écran (0 = vertical).
      dev = math.atan2(nz, ny) * 180 / math.pi - _offPlumb;
    } else {
      // Niveau (horizon) : écart au quart-de-tour le plus proche, pour que ce
      // soit ~0 dès que le téléphone est droit (debout ou couché sur la
      // tranche).
      final double roll = math.atan2(nx, ny) * 180 / math.pi - _offLevel;
      dev = roll - (roll / 90).roundToDouble() * 90;
    }

    // Détection du niveau selon le mode actif.
    final bool nowLevel;
    if (edge) {
      nowLevel = dev.abs() < _levelThresholdDeg;
    } else {
      nowLevel = _totalTiltDeg(nx - _offX, ny - _offY, nz) < _levelThresholdDeg;
    }

    // Vibration au moment précis où l'on atteint le niveau (pas lors d'un
    // changement de mode).
    final bool modeChanged = edge != _edgeMode;
    if (!modeChanged && nowLevel && !_isLevel) {
      HapticFeedback.mediumImpact();
    }

    setState(() {
      _fx = nx;
      _fy = ny;
      _fz = nz;
      _hasReading = true;
      _edgeMode = edge;
      _dev = dev;
      _isLevel = modeChanged ? false : nowLevel;
    });
  }

  // --- Calculs d'angles (en degrés) ---

  double get _cx => _fx - _offX;
  double get _cy => _fy - _offY;

  double get _rollDeg => math.atan2(_cx, _fz) * 180 / math.pi;
  double get _pitchDeg => math.atan2(_cy, _fz) * 180 / math.pi;
  double get _totalDeg => _totalTiltDeg(_cx, _cy, _fz);

  double _totalTiltDeg(double x, double y, double z) =>
      math.atan2(math.sqrt(x * x + y * y), z.abs()) * 180 / math.pi;

  MeasureKind get _kind => !_edgeMode
      ? MeasureKind.flat
      : (_edgeVertical ? MeasureKind.plumb : MeasureKind.level);

  /// Valeur principale affichée et enregistrée.
  double get _primary => _edgeMode ? _dev : _totalDeg;

  /// Position normalisée de la bulle (œil-de-bœuf) dans [-1, 1].
  Offset get _bullseyeBubble {
    final double s = 1 / math.sin(_maxTiltDeg * math.pi / 180);
    double nx = -(_cx / _g) * s;
    double ny = (_cy / _g) * s;
    final double mag = math.sqrt(nx * nx + ny * ny);
    if (mag > 1) {
      nx /= mag;
      ny /= mag;
    }
    return Offset(nx, ny);
  }

  /// Position normalisée de la bulle le long de la fiole.
  double get _tubeBubble =>
      (-_dev / _maxEdgeDeg).clamp(-1.0, 1.0).toDouble();

  /// Rotation de la ligne d'horizon = roulis complet du téléphone (elle reste
  /// ainsi horizontale par rapport au monde).
  double get _horizonRoll =>
      math.atan2(_fx, _fy) * 180 / math.pi - _offLevel;

  double get _proximity {
    final double err = _edgeMode ? _dev.abs() : _totalDeg;
    return (1 - err / _greenStartDeg).clamp(0.0, 1.0).toDouble();
  }

  bool get _isCalibratedForMode => switch (_kind) {
        MeasureKind.flat => _offX != 0 || _offY != 0,
        MeasureKind.level => _offLevel != 0,
        MeasureKind.plumb => _offPlumb != 0,
      };

  bool get _hasAnyCalibration =>
      _offX != 0 || _offY != 0 || _offLevel != 0 || _offPlumb != 0;

  // --- Actions ---

  void _setEdgeVertical(bool vertical) {
    if (vertical == _edgeVertical) return;
    HapticFeedback.selectionClick();
    setState(() {
      _edgeVertical = vertical;
      _isLevel = false;
    });
  }

  void _calibrate() {
    HapticFeedback.selectionClick();
    setState(() {
      switch (_kind) {
        case MeasureKind.flat:
          _offX = _fx;
          _offY = _fy;
        case MeasureKind.level:
          _offLevel += _dev;
        case MeasureKind.plumb:
          _offPlumb += _dev;
      }
    });
  }

  void _resetCalibration() {
    HapticFeedback.selectionClick();
    setState(() {
      _offX = 0;
      _offY = 0;
      _offLevel = 0;
      _offPlumb = 0;
    });
  }

  void _toggleHold() {
    HapticFeedback.selectionClick();
    setState(() => _held = !_held);
  }

  Future<void> _save() async {
    HapticFeedback.mediumImpact();
    final AppLocalizations l = AppLocalizations.of(context);
    final m = Measurement(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      kind: _kind,
      primary: _primary,
      roll: _edgeMode ? null : _rollDeg,
      pitch: _edgeMode ? null : _pitchDeg,
    );
    await MeasurementStore.add(m);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(l.measurementSaved),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(label: l.rate, onPressed: _openHistory),
        ),
      );
  }

  /// Transition légère (fondu + léger glissement) pour les écrans de menu.
  Route<T> _menuRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.035),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  /// Ouvre un menu en suspendant les mises à jour du capteur (les rebuilds
  /// à 50 Hz derrière le menu rendraient l'animation saccadée).
  Future<void> _runMenu(Future<void> Function() open) async {
    _visible = false;
    await open();
    if (mounted) _visible = true;
  }

  void _openHistory() {
    _runMenu(() => Navigator.of(context).push(
          _menuRoute<void>(const HistoryPage()),
        ));
  }

  void _openAbout() {
    _runMenu(() => Navigator.of(context).push(
          _menuRoute<void>(const AboutPage()),
        ));
  }

  void _openLanguagePicker() {
    _runMenu(() => showModalBottomSheet<void>(
          context: context,
          backgroundColor: const Color(0xFF12181F),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (_) => const _LanguageSheet(),
        ));
  }

  // --- Mise en forme ---

  String _fmt(double v) {
    final double clean = v.abs() < 0.05 ? 0 : v;
    return '${clean >= 0 ? '' : '−'}${clean.abs().toStringAsFixed(1)}°';
  }

  String _edgeHint(AppLocalizations l) {
    if (_isLevel) return _edgeVertical ? l.hintPlumb : l.hintLevel;
    if (_edgeVertical) return l.hintCenterBubble;
    return _tubeBubble > 0 ? l.hintLowerRight : l.hintLowerLeft;
  }

  /// Vue centrale selon le mode : œil-de-bœuf (à plat), horizon (niveau sur
  /// la tranche) ou fiole verticale (aplomb).
  Widget _buildCentral(double proximity) {
    if (!_edgeMode) {
      return _BullseyeView(
        key: const ValueKey('bullseye'),
        bubble: _bullseyeBubble,
        proximity: proximity,
        isLevel: _isLevel,
      );
    }
    if (_edgeVertical) {
      return _TubeView(
        key: const ValueKey('tube-v'),
        bubblePos: _tubeBubble,
        vertical: true,
        proximity: proximity,
        isLevel: _isLevel,
      );
    }
    return _HorizonView(
      key: const ValueKey('horizon'),
      angleDeg: _horizonRoll,
      bigText: _fmt(_dev),
      proximity: proximity,
      isLevel: _isLevel,
    );
  }

  /// En mode Niveau (horizon), le grand chiffre est dessiné sur la vue ; on ne
  /// garde qu'un indice dessous. Sinon, lecture complète.
  Widget _buildReadout() {
    final AppLocalizations l = AppLocalizations.of(context);
    if (_edgeMode && !_edgeVertical) {
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: _HintPill(text: _edgeHint(l), isLevel: _isLevel),
      );
    }
    return _Readout(
      kind: _kind,
      bigText: _fmt(_primary),
      isLevel: _isLevel,
      rollText: _fmt(_rollDeg),
      pitchText: _fmt(_pitchDeg),
      edgeHint: _edgeHint(l),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double proximity = _proximity;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.5),
            radius: 1.2,
            colors: [Color(0xFF12181F), Color(0xFF0B0E11)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
            child: Column(
              children: [
                _Header(
                  kind: _kind,
                  isLevel: _isLevel,
                  held: _held,
                  edgeMode: _edgeMode,
                  edgeVertical: _edgeVertical,
                  onSelectVertical: _setEdgeVertical,
                  onHistory: _openHistory,
                  onLanguage: _openLanguagePicker,
                  onAbout: _openAbout,
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    child: _buildCentral(proximity),
                  ),
                ),
                const SizedBox(height: 6),
                _buildReadout(),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: kLevelGreen,
                    foregroundColor: const Color(0xFF06210F),
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  icon: const Icon(Icons.bookmark_add_rounded),
                  label: Text(AppLocalizations.of(context).saveMeasurement),
                ),
                const SizedBox(height: 14),
                _Controls(
                  held: _held,
                  isCalibrated: _isCalibratedForMode,
                  canReset: _hasAnyCalibration,
                  onCalibrate: _calibrate,
                  onReset: _resetCalibration,
                  onToggleHold: _toggleHold,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BullseyeView extends StatelessWidget {
  const _BullseyeView({
    super.key,
    required this.bubble,
    required this.proximity,
    required this.isLevel,
  });

  final Offset bubble;
  final double proximity;
  final bool isLevel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: BubbleLevelPainter(
              bubble: bubble,
              proximity: proximity,
              isLevel: isLevel,
            ),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _TubeView extends StatelessWidget {
  const _TubeView({
    super.key,
    required this.bubblePos,
    required this.vertical,
    required this.proximity,
    required this.isLevel,
  });

  final double bubblePos;
  final bool vertical;
  final double proximity;
  final bool isLevel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: vertical ? 12 : 24,
          horizontal: vertical ? 24 : 0,
        ),
        child: AspectRatio(
          aspectRatio: vertical ? 0.42 : 2.6,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: TubeLevelPainter(
                bubblePos: bubblePos,
                vertical: vertical,
                proximity: proximity,
                isLevel: isLevel,
              ),
              size: Size.infinite,
            ),
          ),
        ),
      ),
    );
  }
}

class _HorizonView extends StatelessWidget {
  const _HorizonView({
    super.key,
    required this.angleDeg,
    required this.bigText,
    required this.proximity,
    required this.isLevel,
  });

  final double angleDeg;
  final String bigText;
  final double proximity;
  final bool isLevel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: HorizonLevelPainter(
                angleDeg: angleDeg,
                proximity: proximity,
                isLevel: isLevel,
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  bigText,
                  style: TextStyle(
                    fontSize: 60,
                    fontWeight: FontWeight.w200,
                    height: 1,
                    letterSpacing: -1,
                    color: Colors.white,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 14,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppLocalizations.of(context).subOnEdge,
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 1,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Feuille de sélection de la langue (Système / Français / English).
class _LanguageSheet extends StatelessWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final LocaleController controller = LocaleController.of(context);
    final String? current = controller.locale?.languageCode;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l.language,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          _option(
            context,
            controller,
            leading:
                const Icon(Icons.smartphone_rounded, color: Colors.white70),
            label: l.systemDefault,
            code: null,
            current: current,
          ),
          _option(
            context,
            controller,
            leading: const Text('🇫🇷', style: TextStyle(fontSize: 22)),
            label: 'Français',
            code: 'fr',
            current: current,
          ),
          _option(
            context,
            controller,
            leading: const Text('🇬🇧', style: TextStyle(fontSize: 22)),
            label: 'English',
            code: 'en',
            current: current,
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _option(
    BuildContext context,
    LocaleController controller, {
    required Widget leading,
    required String label,
    required String? code,
    required String? current,
  }) {
    final bool selected = code == current;
    return ListTile(
      leading: leading,
      title: Text(
        label,
        style: TextStyle(
          color: Colors.white,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      trailing: selected
          ? const Icon(Icons.check_rounded, color: kLevelGreen)
          : null,
      onTap: () {
        controller.setLocale(code == null ? null : Locale(code));
        Navigator.pop(context);
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.kind,
    required this.isLevel,
    required this.held,
    required this.edgeMode,
    required this.edgeVertical,
    required this.onSelectVertical,
    required this.onHistory,
    required this.onLanguage,
    required this.onAbout,
  });

  final MeasureKind kind;
  final bool isLevel;
  final bool held;
  final bool edgeMode;
  final bool edgeVertical;
  final ValueChanged<bool> onSelectVertical;
  final VoidCallback onHistory;
  final VoidCallback onLanguage;
  final VoidCallback onAbout;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final String status = held
        ? l.statusFrozen
        : isLevel
            ? (kind == MeasureKind.plumb ? l.statusPlumb : l.statusLevel)
            : l.statusAdjust;
    final Color statusColor =
        !held && isLevel ? kLevelGreen : const Color(0xFF8AA0B4);

    return Column(
      children: [
        SizedBox(
          height: 48,
          child: Stack(
            children: [
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.blur_circular_rounded,
                        color: Colors.white.withValues(alpha: 0.85), size: 22),
                    const SizedBox(width: 8),
                    Text(
                      l.appTitle,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: onLanguage,
                    tooltip: l.language,
                    icon: Icon(Icons.translate_rounded,
                        color: Colors.white.withValues(alpha: 0.8), size: 22),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: onAbout,
                    tooltip: l.about,
                    icon: Icon(Icons.info_outline_rounded,
                        color: Colors.white.withValues(alpha: 0.8), size: 22),
                  ),
                  IconButton(
                    onPressed: onHistory,
                    tooltip: l.myMeasurements,
                    icon: Icon(Icons.bookmarks_rounded,
                        color: Colors.white.withValues(alpha: 0.8), size: 22),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        edgeMode
            ? _EdgeToggle(vertical: edgeVertical, onSelect: onSelectVertical)
            : const _ModeChip(),
        const SizedBox(height: 6),
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 250),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
            color: statusColor,
          ),
          child: Text(status),
        ),
      ],
    );
  }
}

/// Pastille statique affichée en mode à plat.
class _ModeChip extends StatelessWidget {
  const _ModeChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.crop_free_rounded,
              size: 15, color: Colors.white.withValues(alpha: 0.7)),
          const SizedBox(width: 6),
          Text(
            AppLocalizations.of(context).modeFlat,
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 0.3,
              color: Colors.white.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sélecteur segmenté « Niveau / Aplomb » affiché en mode tranche.
class _EdgeToggle extends StatelessWidget {
  const _EdgeToggle({required this.vertical, required this.onSelect});

  final bool vertical;
  final ValueChanged<bool> onSelect;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _segment(
            label: l.toggleLevel,
            icon: Icons.horizontal_rule_rounded,
            selected: !vertical,
            onTap: () => onSelect(false),
          ),
          _segment(
            label: l.togglePlumb,
            icon: Icons.height_rounded,
            selected: vertical,
            onTap: () => onSelect(true),
          ),
        ],
      ),
    );
  }

  Widget _segment({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? kLevelGreen.withValues(alpha: 0.16)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? kLevelGreen : Colors.white.withValues(alpha: 0.6),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Readout extends StatelessWidget {
  const _Readout({
    required this.kind,
    required this.bigText,
    required this.isLevel,
    required this.rollText,
    required this.pitchText,
    required this.edgeHint,
  });

  final MeasureKind kind;
  final String bigText;
  final bool isLevel;
  final String rollText;
  final String pitchText;
  final String edgeHint;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool flat = kind == MeasureKind.flat;
    final String sub = switch (kind) {
      MeasureKind.flat => l.subInclination,
      MeasureKind.level => l.subOffLevel,
      MeasureKind.plumb => l.subPlumb,
    };
    return Column(
      children: [
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: TextStyle(
            fontSize: 52,
            fontWeight: FontWeight.w200,
            height: 1,
            letterSpacing: -1,
            color: isLevel ? kLevelGreen : Colors.white,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          child: Text(bigText),
        ),
        const SizedBox(height: 4),
        Text(
          sub,
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 1,
            color: Colors.white.withValues(alpha: 0.4),
          ),
        ),
        const SizedBox(height: 14),
        flat
            ? Row(
                children: [
                  Expanded(
                    child: _StatTile(label: l.tileLeftRight, value: rollText),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatTile(label: l.tileFrontBack, value: pitchText),
                  ),
                ],
              )
            : _HintPill(text: edgeHint, isLevel: isLevel),
      ],
    );
  }
}

class _HintPill extends StatelessWidget {
  const _HintPill({required this.text, required this.isLevel});

  final String text;
  final bool isLevel;

  @override
  Widget build(BuildContext context) {
    final Color color = isLevel ? kLevelGreen : const Color(0xFF8AA0B4);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isLevel ? 0.12 : 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isLevel ? Icons.check_circle_rounded : Icons.swap_horiz_rounded,
            size: 20,
            color: color,
          ),
          const SizedBox(width: 10),
          Text(
            text,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: Colors.white,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 0.5,
              color: Colors.white.withValues(alpha: 0.45),
            ),
          ),
        ],
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.held,
    required this.isCalibrated,
    required this.canReset,
    required this.onCalibrate,
    required this.onReset,
    required this.onToggleHold,
  });

  final bool held;
  final bool isCalibrated;
  final bool canReset;
  final VoidCallback onCalibrate;
  final VoidCallback onReset;
  final VoidCallback onToggleHold;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _RoundAction(
          icon: Icons.center_focus_strong_rounded,
          label: l.calibrate,
          highlighted: isCalibrated,
          onTap: onCalibrate,
        ),
        _RoundAction(
          icon: held ? Icons.play_arrow_rounded : Icons.pause_rounded,
          label: held ? l.resume : l.freeze,
          onTap: onToggleHold,
        ),
        _RoundAction(
          icon: Icons.restart_alt_rounded,
          label: l.reset,
          enabled: canReset,
          onTap: onReset,
        ),
      ],
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
    this.enabled = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final Color base =
        highlighted ? kLevelGreen : Colors.white.withValues(alpha: 0.9);
    return Opacity(
      opacity: enabled ? 1 : 0.35,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: highlighted
                ? kLevelGreen.withValues(alpha: 0.14)
                : Colors.white.withValues(alpha: 0.05),
            shape: CircleBorder(
              side: BorderSide(
                color: highlighted
                    ? kLevelGreen.withValues(alpha: 0.5)
                    : Colors.white.withValues(alpha: 0.1),
              ),
            ),
            child: InkResponse(
              onTap: enabled ? onTap : null,
              radius: 32,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Icon(icon, color: base, size: 24),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
