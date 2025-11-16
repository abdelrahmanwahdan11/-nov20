import 'package:flutter/material.dart';

class PowerRanking {
  const PowerRanking({
    required this.id,
    required this.teamId,
    required this.teamName,
    required this.badgeUrl,
    required this.position,
    required this.formIndex,
    required this.momentum,
    required this.rising,
    required this.summaryKey,
    required this.trendLabelKey,
    required this.highlightValue,
    required this.accentColor,
  });

  final String id;
  final String teamId;
  final String teamName;
  final String badgeUrl;
  final int position;
  final double formIndex;
  final double momentum;
  final bool rising;
  final String summaryKey;
  final String trendLabelKey;
  final String highlightValue;
  final Color accentColor;
}
