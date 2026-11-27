import 'package:material_ui/material_ui.dart';
import 'package:papaja/widgets/ambient_background.dart';
import 'package:papaja/widgets/assistant_app_bar.dart';

class ManagerDashboardScreen extends StatelessWidget {
  const ManagerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AssistantAppBar(title: 'Manager'),
        body: SizedBox.expand(),
      ),
    );
  }
}
