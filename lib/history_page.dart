import 'package:flutter/material.dart';

import 'bubble_level_painter.dart';
import 'l10n/app_localizations.dart';
import 'measurement.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<Measurement> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final items = await MeasurementStore.load();
    if (!mounted) return;
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  Future<void> _setRating(Measurement m, int rating) async {
    setState(() => m.rating = rating);
    await MeasurementStore.update(m);
  }

  Future<void> _editLabel(Measurement m) async {
    final l = AppLocalizations.of(context);
    final controller = TextEditingController(text: m.label);
    final String? result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF161C23),
        title: Text(l.dialogName),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: l.dialogHintExample),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text(l.save),
          ),
        ],
      ),
    );
    if (result != null) {
      setState(() => m.label = result.trim());
      await MeasurementStore.update(m);
    }
  }

  Future<void> _delete(Measurement m) async {
    final l = AppLocalizations.of(context);
    setState(() => _items.remove(m));
    await MeasurementStore.delete(m.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l.measurementDeleted)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.myMeasurements),
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.4),
            radius: 1.3,
            colors: [Color(0xFF12181F), Color(0xFF0B0E11)],
          ),
        ),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _items.isEmpty
                ? const _EmptyState()
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                        16, 8, 16, 24 + MediaQuery.paddingOf(context).bottom),
                    itemCount: _items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, i) => _MeasurementCard(
                      m: _items[i],
                      onRate: (r) => _setRating(_items[i], r),
                      onEdit: () => _editLabel(_items[i]),
                      onDelete: () => _delete(_items[i]),
                    ),
                  ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.straighten_rounded,
              size: 56, color: Colors.white.withValues(alpha: 0.25)),
          const SizedBox(height: 16),
          Text(
            l.emptyTitle,
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l.emptyHint,
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.35),
            ),
          ),
        ],
      ),
    );
  }
}

class _MeasurementCard extends StatelessWidget {
  const _MeasurementCard({
    required this.m,
    required this.onRate,
    required this.onEdit,
    required this.onDelete,
  });

  final Measurement m;
  final ValueChanged<int> onRate;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  static String _fmt(double v) {
    final double clean = v.abs() < 0.05 ? 0 : v;
    return '${clean >= 0 ? '' : '−'}${clean.abs().toStringAsFixed(1)}°';
  }

  String _kindLabel(AppLocalizations l) => switch (m.kind) {
        MeasureKind.flat => l.kindFlat,
        MeasureKind.plumb => l.kindPlumb,
        MeasureKind.level => l.kindLevel,
      };

  String _valueLine(AppLocalizations l) => switch (m.kind) {
        MeasureKind.flat =>
          l.cardFlatValues(_fmt(m.roll ?? 0), _fmt(m.pitch ?? 0)),
        MeasureKind.plumb => l.cardPlumb,
        MeasureKind.level => l.cardLevel,
      };

  String get _dateLine {
    final d = m.timestamp;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year}  ${two(d.hour)}:${two(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final Color accent = m.isLevel ? kLevelGreen : const Color(0xFF9AB0C4);
    return Dismissible(
      key: ValueKey(m.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: const Color(0xFFE5484D).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(Icons.delete_outline_rounded,
            color: Color(0xFFE5484D)),
      ),
      onDismissed: (_) => onDelete(),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _kindLabel(l),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: accent,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  _dateLine,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  _fmt(m.primary),
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w300,
                    color: m.isLevel ? kLevelGreen : Colors.white,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _valueLine(l),
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (m.label.isNotEmpty)
                  Expanded(
                    child: Text(
                      m.label,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                else
                  Expanded(
                    child: TextButton.icon(
                      onPressed: onEdit,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        alignment: Alignment.centerLeft,
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: Text(l.nameIt),
                    ),
                  ),
                if (m.label.isNotEmpty)
                  IconButton(
                    onPressed: onEdit,
                    icon: Icon(Icons.edit_outlined,
                        size: 18, color: Colors.white.withValues(alpha: 0.5)),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 4),
            _StarRating(rating: m.rating, onRate: onRate),
          ],
        ),
      ),
    );
  }
}

class _StarRating extends StatelessWidget {
  const _StarRating({required this.rating, required this.onRate});

  final int rating;
  final ValueChanged<int> onRate;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(5, (i) {
        final int value = i + 1;
        final bool filled = value <= rating;
        return IconButton(
          onPressed: () => onRate(rating == value ? value - 1 : value),
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 2),
          constraints: const BoxConstraints(),
          icon: Icon(
            filled ? Icons.star_rounded : Icons.star_outline_rounded,
            size: 30,
            color: filled
                ? const Color(0xFFFFC94D)
                : Colors.white.withValues(alpha: 0.3),
          ),
        );
      }),
    );
  }
}
