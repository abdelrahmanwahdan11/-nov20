import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_background.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/match.dart';
import '../../data/models/player.dart';
import '../../data/models/team.dart';

enum _ComparisonType { clubs, players, matches }

class ComparisonScreen extends StatefulWidget {
  const ComparisonScreen({super.key, this.initialPayload});
  static const routeName = '/compare';

  final Object? initialPayload;

  @override
  State<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends State<ComparisonScreen> {
  _ComparisonType _type = _ComparisonType.clubs;
  Object? _selectionA;
  Object? _selectionB;

  @override
  void initState() {
    super.initState();
    _hydrateInitialPayload();
  }

  void _hydrateInitialPayload() {
    final payload = widget.initialPayload;
    if (payload is Player) {
      _type = _ComparisonType.players;
      _selectionA = payload;
    } else if (payload is Match) {
      _type = _ComparisonType.matches;
      _selectionA = payload;
    } else if (payload is Team) {
      _selectionA = payload;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final metrics = _buildMetricData(l10n);
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l10n.t('comparison'))),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(l10n.t('compare_mode').toUpperCase(), style: Theme.of(context).textTheme.labelLarge),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                children: [
                  _buildTypeChip(l10n.t('compare_clubs'), _ComparisonType.clubs),
                  _buildTypeChip(l10n.t('compare_players'), _ComparisonType.players),
                  _buildTypeChip(l10n.t('compare_matches'), _ComparisonType.matches),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _SelectionCard(
                      title: l10n.t('side_a'),
                      hint: _hintForType(l10n),
                      selection: _selectionA,
                      items: _itemsForType(),
                      labelBuilder: _labelForItem,
                      detailBuilder: _detailForItem,
                      onChanged: (value) => setState(() => _selectionA = value),
                      onClear: _selectionA == null ? null : () => setState(() => _selectionA = null),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _SelectionCard(
                      title: l10n.t('side_b'),
                      hint: _hintForType(l10n),
                      selection: _selectionB,
                      items: _itemsForType(),
                      labelBuilder: _labelForItem,
                      detailBuilder: _detailForItem,
                      onChanged: (value) => setState(() => _selectionB = value),
                      onClear: _selectionB == null ? null : () => setState(() => _selectionB = null),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Expanded(
                child: GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: metrics.isEmpty
                      ? Center(child: Text(l10n.t('comparison_empty')))
                      : ListView.separated(
                          itemCount: metrics.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) => _ComparisonRow(data: metrics[index]),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeChip(String label, _ComparisonType type) {
    return ChoiceChip(
      label: Text(label),
      selected: _type == type,
      onSelected: (_) {
        setState(() {
          _type = type;
          _selectionA = null;
          _selectionB = null;
        });
      },
    );
  }

  String _hintForType(AppLocalizations l10n) {
    switch (_type) {
      case _ComparisonType.clubs:
        return l10n.t('pick_team');
      case _ComparisonType.players:
        return l10n.t('pick_player');
      case _ComparisonType.matches:
        return l10n.t('pick_match');
    }
  }

  List<Object> _itemsForType() {
    switch (_type) {
      case _ComparisonType.clubs:
        return teams;
      case _ComparisonType.players:
        return players;
      case _ComparisonType.matches:
        return matches;
    }
  }

  String _labelForItem(Object item) {
    if (item is Team) return item.name;
    if (item is Player) return item.name;
    if (item is Match) return '${item.home.name} vs ${item.away.name}';
    return '';
  }

  String _detailForItem(Object item) {
    if (item is Team) return '${item.league} • ${item.country}';
    if (item is Player) return '${item.club} • ${item.position}';
    if (item is Match) return '${item.league} • ${item.status}';
    return '';
  }

  List<_MetricRowData> _buildMetricData(AppLocalizations l10n) {
    if (_selectionA == null || _selectionB == null) {
      return const [];
    }
    switch (_type) {
      case _ComparisonType.clubs:
        final a = _selectionA as Team;
        final b = _selectionB as Team;
        return [
          _MetricRowData(label: l10n.t('points'), aValue: a.points.toDouble(), bValue: b.points.toDouble()),
          _MetricRowData(label: l10n.t('wins'), aValue: a.wins.toDouble(), bValue: b.wins.toDouble()),
          _MetricRowData(label: l10n.t('draws'), aValue: a.draws.toDouble(), bValue: b.draws.toDouble()),
          _MetricRowData(label: l10n.t('goals_for'), aValue: a.goalsFor.toDouble(), bValue: b.goalsFor.toDouble()),
          _MetricRowData(label: l10n.t('goals_against'), aValue: a.goalsAgainst.toDouble(), bValue: b.goalsAgainst.toDouble()),
          _MetricRowData(label: l10n.t('clean_sheets'), aValue: a.cleanSheets.toDouble(), bValue: b.cleanSheets.toDouble()),
        ];
      case _ComparisonType.players:
        final a = _selectionA as Player;
        final b = _selectionB as Player;
        return [
          _MetricRowData(label: l10n.t('goals'), aValue: a.goals.toDouble(), bValue: b.goals.toDouble()),
          _MetricRowData(label: l10n.t('assists'), aValue: a.assists.toDouble(), bValue: b.assists.toDouble()),
          _MetricRowData(label: l10n.t('appearances'), aValue: a.appearances.toDouble(), bValue: b.appearances.toDouble()),
          _MetricRowData(label: l10n.t('rating'), aValue: a.rating, bValue: b.rating, precision: 1),
          _MetricRowData(label: l10n.t('chances_created'), aValue: a.chancesCreated.toDouble(), bValue: b.chancesCreated.toDouble()),
          _MetricRowData(label: l10n.t('shots'), aValue: a.shots.toDouble(), bValue: b.shots.toDouble()),
        ];
      case _ComparisonType.matches:
        final a = _selectionA as Match;
        final b = _selectionB as Match;
        double totalGoals(Match match) => (match.homeScore + match.awayScore).toDouble();
        return [
          _MetricRowData(label: l10n.t('total_goals'), aValue: totalGoals(a), bValue: totalGoals(b)),
          _MetricRowData(label: l10n.t('home_score'), aValue: a.homeScore.toDouble(), bValue: b.homeScore.toDouble()),
          _MetricRowData(label: l10n.t('away_score'), aValue: a.awayScore.toDouble(), bValue: b.awayScore.toDouble()),
          _MetricRowData(label: l10n.t('kickoff'), aValue: a.dateTime.hour.toDouble(), bValue: b.dateTime.hour.toDouble()),
        ];
    }
  }
}

class _SelectionCard extends StatelessWidget {
  const _SelectionCard({
    required this.title,
    required this.hint,
    required this.selection,
    required this.items,
    required this.labelBuilder,
    required this.detailBuilder,
    required this.onChanged,
    this.onClear,
  });

  final String title;
  final String hint;
  final Object? selection;
  final List<Object> items;
  final String Function(Object item) labelBuilder;
  final String Function(Object item) detailBuilder;
  final ValueChanged<Object?> onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
              if (onClear != null)
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: onClear,
                ),
            ],
          ),
          DropdownButton<Object?>(
            isExpanded: true,
            hint: Text(hint),
            value: selection,
            items: items
                .map(
                  (item) => DropdownMenuItem<Object?>(
                    value: item,
                    child: Text(labelBuilder(item)),
                  ),
                )
                .toList(),
            onChanged: onChanged,
          ),
          if (selection != null) ...[
            const SizedBox(height: 8),
            Text(detailBuilder(selection!), style: Theme.of(context).textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

class _MetricRowData {
  const _MetricRowData({
    required this.label,
    required this.aValue,
    required this.bValue,
    this.precision = 0,
  });

  final String label;
  final double aValue;
  final double bValue;
  final int precision;
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({required this.data});
  final _MetricRowData data;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final aLead = data.aValue >= data.bValue;
    final sum = (data.aValue + data.bValue).clamp(1, double.infinity);
    final aRatio = (data.aValue / sum).clamp(0.0, 1.0);
    final bRatio = (data.bValue / sum).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(data.label.toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _valueTile(value: data.aValue, ratio: aRatio, highlight: aLead, color: colors.primary, precision: data.precision)),
            const SizedBox(width: 12),
            Expanded(child: _valueTile(value: data.bValue, ratio: bRatio, highlight: !aLead, color: colors.secondary, precision: data.precision)),
          ],
        ),
      ],
    );
  }

  Widget _valueTile({
    required double value,
    required double ratio,
    required bool highlight,
    required Color color,
    required int precision,
  }) {
    return Stack(
      children: [
        Container(
          height: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white12,
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          height: 48,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: highlight
                ? LinearGradient(colors: [color.withOpacity(0.2), color.withOpacity(0.5)])
                : LinearGradient(colors: [Colors.white10, Colors.white12]),
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              stops: [ratio, ratio],
              colors: [Colors.transparent, Colors.black.withOpacity(0.05)],
            ),
          ),
          child: Center(
            child: Text(
              value.toStringAsFixed(precision),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}
