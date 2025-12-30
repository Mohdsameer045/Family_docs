import 'dart:io';
import 'package:flutter/material.dart';
import '../models/family_member.dart';

class FamilyCard extends StatelessWidget {
  final FamilyMember member;
  final VoidCallback onTap;

  const FamilyCard({
    super.key,
    required this.member,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(18),

          // 🔑 DARK MODE FIX
          border: isDark
              ? Border.all(
            color: Colors.white.withOpacity(0.08),
          )
              : null,

          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.5) // stronger in dark
                  : Colors.black.withOpacity(0.12),
              blurRadius: isDark ? 10 : 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: FileImage(
                File(member.imagePath),
              ),
            ),

            const SizedBox(height: 10),

            // 👤 NAME
            Text(
              member.name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),

            const SizedBox(height: 4),

            // 👥 RELATION
            Text(
              member.relation,
              style: TextStyle(
                fontSize: 14,
                color: textColor.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
