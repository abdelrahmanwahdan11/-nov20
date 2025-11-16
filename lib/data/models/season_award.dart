import 'package:flutter/material.dart';

enum SeasonAwardType { player, club }

class SeasonAward {
  const SeasonAward({
    required this.id,
    required this.titleKey,
    required this.descriptionKey,
    required this.highlightLabelKey,
    required this.highlightValue,
    required this.metricLabelKey,
    required this.metricValue,
    required this.winnerId,
    required this.winnerName,
    required this.winnerType,
    required this.imageUrl,
    this.accentColor = const Color(0xFF4F7CFF),
  });

  final String id;
  final String titleKey;
  final String descriptionKey;
  final String highlightLabelKey;
  final String highlightValue;
  final String metricLabelKey;
  final String metricValue;
  final String winnerId;
  final String winnerName;
  final SeasonAwardType winnerType;
  final String imageUrl;
  final Color accentColor;
}
