import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:papaja/core/router/app_router.dart';
import 'package:papaja/widgets/ambient_background.dart';
import 'package:papaja/widgets/assistant_app_bar.dart';
import 'package:papaja/widgets/role_card.dart';

class CrewTimerCategoryScreen extends StatelessWidget {
  const CrewTimerCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AssistantAppBar(title: 'Timery', onBack: () => context.pop()),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 700;
            final cards = [
              RoleCard(
                icon: Icons.local_dining_rounded,
                title: 'Timery - Mięso',
                subtitle: 'Odliczanie dla produktów mięsnych',
                onTap: () => context.push(AppRoutes.meatTimers),
              ),
              RoleCard(
                icon: Icons.sell_rounded,
                title: 'Timery - Naklejki',
                subtitle: 'Odliczanie dla etykiet i naklejek',
                onTap: () => context.push(AppRoutes.stickerTimers),
              ),
            ];

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 920),
                  child: wide
                      ? SizedBox(
                          height: 260,
                          child: Row(
                            children: [
                              Expanded(child: cards[0]),
                              const SizedBox(width: 18),
                              Expanded(child: cards[1]),
                            ],
                          ),
                        )
                      : Column(
                          children: [
                            SizedBox(height: 260, child: cards[0]),
                            const SizedBox(height: 16),
                            SizedBox(height: 260, child: cards[1]),
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
