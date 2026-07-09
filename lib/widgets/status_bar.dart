import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';

class StatusBar extends ConsumerWidget {
  final String title;
  final String? status;
  final String? statusText;

  const StatusBar({
    super.key,
    required this.title,
    this.status,
    this.statusText,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider).theme;
    final isOnline = status == 'online';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.bgPrimary,
        border: Border(
          bottom: BorderSide(color: theme.borderDefault, width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: theme.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: theme.primary.withValues(alpha: 0.6),
                        blurRadius: 8,
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.displayFont.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: theme.primary,
                    letterSpacing: 0.12,
                  ),
                ),
              ],
            ),
            if (status != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: isOnline ? theme.success : theme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    statusText ?? (isOnline ? 'ONLINE' : 'SCANNING'),
                    style: theme.monoFont.copyWith(
                      fontSize: 11,
                      color: isOnline ? theme.success : theme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
