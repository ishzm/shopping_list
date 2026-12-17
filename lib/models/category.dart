import 'package:flutter/material.dart';

enum Category {
  vegetables,
  fruit,
  meat,
  dairy,
  carbs,
  sweets,
  spices,
  convenience,
  hygene,
  other
}

class Category{
  const Category(this.title,this.color);
  final String title;
  final Color color;
}