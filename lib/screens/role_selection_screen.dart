import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:papaja/core/router/app_router.dart';
import 'package:papaja/core/theme/app_colors.dart';
import 'package:papaja/widgets/ambient_background.dart';
import 'package:papaja/widgets/role_card.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 760;
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight - 52),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _entrancePiece(0, 0.45, const _BrandLockup()),
                      const SizedBox(height: 36),
                      _entrancePiece(
                        0.12,
                        0.55,
                        const _Headline(),
                      ),
                      const SizedBox(height: 28),
                      _entrancePiece(
                        0.22,
                        0.85,
                        wide
                            ? SizedBox(
                                height: 250,
                                child: Row(
                                  children: [
                                    Expanded(child: _crewCard(context)),
                                    const SizedBox(width: 18),
                                    Expanded(child: _managerCard(context)),
                                  ],
                                ),
                              )
                            : Column(
                                children: [
                                  SizedBox(height: 196, child: _crewCard(context)),
                                  const SizedBox(height: 16),
                                  SizedBox(
                                    height: 196,
                                    child: _managerCard(context),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _entrancePiece(double start, double end, Widget child) {
    final animation = CurvedAnimation(
      parent: _entrance,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Opacity(
          opacity: animation.value,
          child: Transform.translate(
            offset: Offset(0, (1 - animation.value) * 18),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  Widget _crewCard(BuildContext context) {
    return RoleCard(
      icon: Icons.restaurant_rounded,
      title: 'Crew',
      subtitle: 'Zmywak i panierowanie',
      onTap: () => context.go(AppRoutes.crew),
    );
  }

  Widget _managerCard(BuildContext context) {
    return RoleCard(
      icon: Icons.admin_panel_settings_rounded,
      title: 'Manager',
      subtitle: 'Prowadzenie zmiany',
      onTap: () => context.go(AppRoutes.manager),
    );
  }
}

class _BrandLockup extends StatelessWidget {
  const _BrandLockup();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.iconWell,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderBright),
          ),
          child: const Icon(
            Icons.lunch_dining_rounded,
            color: AppColors.accentBright,
            size: 22,
          ),
        ),
        const SizedBox(width: 12),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'POPEYES',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 2.4,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'ASSISTANT',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 3.1,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Wybierz profil',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 34,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.6,
            height: 1.05,
          ),
        ),
        SizedBox(height: 10),
        Text(
          'Stanowisko załogi albo pulpit menedżera zmiany.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 15,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
