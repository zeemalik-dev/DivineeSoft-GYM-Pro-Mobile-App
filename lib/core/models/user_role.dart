import 'package:flutter/material.dart';

/// Strongly typed user roles for GymPro onboarding and login flows.
enum UserRole {
  admin(
    id: 'admin',
    title: 'Gym Owner / Administrator',
    shortLabel: 'Gym Owner',
    description:
        'Manage your gym, members, memberships, payments, and operations.',
    icon: Icons.dashboard_customize_rounded,
  ),
  member(
    id: 'member',
    title: 'Gym Member',
    shortLabel: 'Gym Member',
    description: 'Access your membership information and personal gym profile.',
    icon: Icons.fitness_center_rounded,
  );

  const UserRole({
    required this.id,
    required this.title,
    required this.shortLabel,
    required this.description,
    required this.icon,
  });

  final String id;
  final String title;
  final String shortLabel;
  final String description;
  final IconData icon;
}
