import 'package:flutter/material.dart';
import '../models/document_model.dart';
import '../utils/document_icons.dart';

class DocumentCard extends StatelessWidget {
  final DocumentType documentType;
  final VoidCallback onTap;

  const DocumentCard({
    super.key,
    required this.documentType,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final iconColor = Theme.of(context).colorScheme.primary;

    return Material(
      color: Colors.transparent, // ✅ REQUIRED
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap, // ✅ NOW THIS WILL WORK
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(18),

            // Dark mode separation
            border: isDark
                ? Border.all(color: Colors.white.withOpacity(0.08))
                : null,

            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withOpacity(0.5)
                    : Colors.black.withOpacity(0.12),
                blurRadius: isDark ? 10 : 6,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                DocumentIcons.getIcon(documentType),
                size: 42,
                color: iconColor,
              ),
              const SizedBox(height: 10),
              Text(
                DocumentIcons.getTitle(documentType),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
