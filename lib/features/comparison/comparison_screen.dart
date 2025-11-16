import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_background.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/player.dart';
import '../../data/models/team.dart';

class ComparisonScreen extends StatefulWidget {
  const ComparisonScreen({super.key, this.initialPayload});
  static const routeName = '/compare';

  final Object? initialPayload;

  @override
  State<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends State<ComparisonScreen> {
  Object? _selectionA;
  Object? _selectionB;

  @override
  void initState() {
    super.initState();
    _selectionA = widget.initialPayload;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l10n.t('comparison'))),
        body: Column(
          children: [
          DropdownButton<Object?>(
            hint: const Text('Pick Club or Player A'),
            value: _selectionA,
            onChanged: (value) => setState(() => _selectionA = value),
            items: [
              ...teams.map((team) => DropdownMenuItem(value: team, child: Text(team.name))),
              ...players.map((player) => DropdownMenuItem(value: player, child: Text(player.name))),
            ],
          ),
          DropdownButton<Object?>(
            hint: const Text('Pick B'),
            value: _selectionB,
            onChanged: (value) => setState(() => _selectionB = value),
            items: [
              ...teams.map((team) => DropdownMenuItem(value: team, child: Text(team.name))),
              ...players.map((player) => DropdownMenuItem(value: player, child: Text(player.name))),
            ],
          ),
          const SizedBox(height: 16),
          if (_selectionA != null && _selectionB != null)
            Expanded(
              child: GlassCard(
                child: Column(
                  children: [
                    _ComparisonRow(label: 'Goals', a: _valueFor('goals', _selectionA), b: _valueFor('goals', _selectionB)),
                    _ComparisonRow(label: 'Points', a: _valueFor('points', _selectionA), b: _valueFor('points', _selectionB)),
                    _ComparisonRow(label: 'Rating', a: _valueFor('rating', _selectionA), b: _valueFor('rating', _selectionB)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _valueFor(String metric, Object? subject) {
    if (subject is Team) {
      switch (metric) {
        case 'points':
          return subject.points.toDouble();
        default:
          return subject.points.toDouble();
      }
    } else if (subject is Player) {
      switch (metric) {
        case 'goals':
          return subject.goals.toDouble();
        case 'rating':
          return subject.rating;
        default:
          return subject.assists.toDouble();
      }
    }
    return 0;
  }
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({required this.label, required this.a, required this.b});
  final String label;
  final double a;
  final double b;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(child: _valueTile(value: a, highlight: a >= b, color: colors.primary)),
          Expanded(child: Center(child: Text(label))),
          Expanded(child: _valueTile(value: b, highlight: b >= a, color: colors.secondary)),
        ],
      ),
    );
  }

  Widget _valueTile({required double value, required bool highlight, required Color color}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlight ? color.withOpacity(0.3) : Colors.white12,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Text(value.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}
