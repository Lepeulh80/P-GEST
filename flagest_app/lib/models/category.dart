import 'package:flutter/material.dart';

class Category {
  final String id;
  final String name;
  final String? description;
  final String? parentCategoryId;
  final Color? color;
  final String? iconPath;
  final bool isActive;
  final int productCount;
  final DateTime createdAt;

  Category({
    required this.id,
    required this.name,
    this.description,
    this.parentCategoryId,
    this.color,
    this.iconPath,
    this.isActive = true,
    this.productCount = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Category copyWith({
    String? id,
    String? name,
    String? description,
    String? parentCategoryId,
    Color? color,
    String? iconPath,
    bool? isActive,
    int? productCount,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      parentCategoryId: parentCategoryId ?? this.parentCategoryId,
      color: color ?? this.color,
      iconPath: iconPath ?? this.iconPath,
      isActive: isActive ?? this.isActive,
      productCount: productCount ?? this.productCount,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'parentCategoryId': parentCategoryId,
      'color': color?.value,
      'iconPath': iconPath,
      'isActive': isActive ? 1 : 0,
      'productCount': productCount,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      parentCategoryId: map['parentCategoryId'],
      color: map['color'] != null ? Color(map['color']) : null,
      iconPath: map['iconPath'],
      isActive: map['isActive'] == 1 || map['isActive'] == true,
      productCount: map['productCount'] as int? ?? 0,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  @override
  String toString() => name;
}
