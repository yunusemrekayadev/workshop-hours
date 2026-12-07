import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../domain/booking.dart';
import 'booking_labels.dart';

/// Accent color for each piece of equipment, shared by tiles, avatars and
/// reservation cards.
Color equipmentColor(BuildContext context, EquipmentKind? kind) {
  final palette = WorkshopPalette.of(context);
  return switch (kind) {
    EquipmentKind.laser => palette.laser,
    EquipmentKind.printer => palette.printer,
    EquipmentKind.bench => palette.bench,
    null => Theme.of(context).colorScheme.primary,
  };
}

/// The app mark: a rounded, gradient square with a workshop tool.
class WorkshopLogo extends StatelessWidget {
  const WorkshopLogo({this.size = 36, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = WorkshopPalette.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: palette.heroGradient,
          borderRadius: BorderRadius.circular(size * 0.3),
          boxShadow: [
            BoxShadow(
              color: palette.heroStart.withValues(alpha: 0.28),
              blurRadius: size * 0.35,
              offset: Offset(0, size * 0.12),
            ),
          ],
        ),
        child: Icon(
          Icons.handyman_rounded,
          size: size * 0.56,
          color: palette.onHero,
        ),
      ),
    );
  }
}

/// A gradient header with a title, a supporting line and optional stats.
class HeroBanner extends StatelessWidget {
  const HeroBanner({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.stats = const [],
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Widget> stats;

  @override
  Widget build(BuildContext context) {
    final palette = WorkshopPalette.of(context);
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: palette.heroGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -18,
            bottom: -26,
            child: ExcludeSemantics(
              child: Icon(
                icon,
                size: 132,
                color: palette.onHero.withValues(alpha: 0.12),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: palette.onHero,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 16,
                      color: palette.onHero.withValues(alpha: 0.9),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        subtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: palette.onHero.withValues(alpha: 0.92),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                if (stats.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Wrap(spacing: 8, runSpacing: 8, children: stats),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A translucent pill that sits on top of a [HeroBanner].
class HeroStat extends StatelessWidget {
  const HeroStat({required this.icon, required this.label, super.key});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = WorkshopPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: palette.onHero.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.onHero.withValues(alpha: 0.24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: palette.onHero),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: palette.onHero,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

/// An uppercase section heading with a leading icon.
class SectionLabel extends StatelessWidget {
  const SectionLabel({
    required this.icon,
    required this.label,
    this.trailing,
    super.key,
  });

  final IconData icon;
  final String label;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: colors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(letterSpacing: 0.1),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A rounded, tinted icon for a piece of equipment.
class EquipmentAvatar extends StatelessWidget {
  const EquipmentAvatar({required this.kind, this.size = 44, super.key});

  final EquipmentKind? kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = equipmentColor(context, kind);
    final equipment = kind;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(
        equipment == null ? Icons.handyman_outlined : equipmentIcon(equipment),
        color: color,
        size: size * 0.54,
      ),
    );
  }
}

/// A small label with an icon, used for slot status and reservation details.
class StatusPill extends StatelessWidget {
  const StatusPill({
    required this.icon,
    required this.label,
    required this.foreground,
    required this.background,
    super.key,
  });

  final IconData icon;
  final String label;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: foreground),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            color: foreground,
            fontWeight: FontWeight.w700,
            fontSize: 12.5,
          ),
        ),
      ],
    ),
  );
}

/// An inline error or stale-data message with an optional action.
class Notice extends StatelessWidget {
  const Notice({required this.message, this.action, super.key});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: colors.onErrorContainer,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: colors.onErrorContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (action != null)
              TextButtonTheme(
                data: TextButtonThemeData(
                  style: TextButton.styleFrom(
                    foregroundColor: colors.onErrorContainer,
                  ),
                ),
                child: action!,
              ),
          ],
        ),
      ),
    );
  }
}

/// A centered icon and message for empty lists.
class EmptyState extends StatelessWidget {
  const EmptyState({required this.icon, required this.message, super.key});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 12),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 40, color: colors.onPrimaryContainer),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
