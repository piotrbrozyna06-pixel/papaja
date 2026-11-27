import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:papaja/core/router/app_router.dart';
import 'package:papaja/widgets/ambient_background.dart';
import 'package:papaja/widgets/assistant_app_bar.dart';
import 'package:papaja/widgets/role_card.dart';

class CrewDashboardScreen extends StatelessWidget {
  const CrewDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const AssistantAppBar(title: 'Crew'),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: RoleCard(
                icon: Icons.timer_rounded,
                title: 'Timery',
                subtitle: 'Odliczanie dla stanowisk załogi',
                onTap: () => context.push(AppRoutes.crewTimers),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
