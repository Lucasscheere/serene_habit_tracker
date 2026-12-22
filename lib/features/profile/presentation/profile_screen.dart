import 'package:material_ui/material_ui.dart';
import '../../../shared/widgets/serene_app_bar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SereneAppBar(title: 'Perfil'),
    );
  }
}