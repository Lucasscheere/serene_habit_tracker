import 'package:material_ui/material_ui.dart';
import '../../../shared/widgets/serene_app_bar.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SereneAppBar(title: 'Progresso'),
    );
  }
}