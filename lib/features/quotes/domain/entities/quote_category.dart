import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class QuoteCategory extends Equatable {
  final String id;
  final String name;
  final String icon;
  final Color color;

  const QuoteCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  @override
  List<Object> get props => [id, name, icon, color];
}
