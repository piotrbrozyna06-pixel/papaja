import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:papaja/core/theme/app_colors.dart';
import 'package:papaja/core/theme/theme.dart';

class AssistantAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AssistantAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.action,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? action;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 8);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 16, 0),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Wróć',
              onPressed: onBack ?? () => context.go('/'),
              icon: const Icon(Icons.chevron_left_rounded, size: 28),
              style: IconButton.styleFrom(
                foregroundColor: AppColors.accentBright,
                backgroundColor: AppColors.iconWell,
                fixedSize: const Size(44, 44),
                side: const BorderSide(color: AppColors.borderBright),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.1,
                ),
              ),
            ),
            ?action,
          ],
        ),
      ),
    );
  }
}
