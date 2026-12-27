import 'package:material_ui/material_ui.dart';

import '../../../auth/domain/auth_user.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.user});

  final AuthUser user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = user.displayName?.trim() ?? '';
    final email = user.email;

    return Column(
      children: [
        _Avatar(name: name, photoUrl: user.photoUrl),
        const SizedBox(height: 24),
        Text(
          name.isEmpty ? 'Usuário' : name,
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (email != null) ...[
          const SizedBox(height: 8),
          Text(
            email,
            style: theme.textTheme.bodyLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        const SizedBox(height: 12),
        Chip(
          avatar: Icon(
            Icons.check_circle_outline,
            color: theme.colorScheme.primary,
          ),
          label: const Text('Conta Google conectada'),
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, required this.photoUrl});

  static const double _size = 96;

  final String name;
  final String? photoUrl;

  String get _initials {
    final parts = name
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    final first = parts.first.characters.first;
    final last = parts.length > 1 ? parts.last.characters.first : '';
    return '$first$last'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final initials = _initials;
    final url = photoUrl;

    final fallback = ColoredBox(
      color: colors.primaryContainer,
      child: Center(
        child: initials.isEmpty
            ? Icon(Icons.person, size: 40, color: colors.onPrimaryContainer)
            : Text(
                initials,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: colors.onPrimaryContainer,
                ),
              ),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox.square(
        dimension: _size,
        child: url == null
            ? fallback
            : Image.network(
                url,
                fit: BoxFit.cover,
                loadingBuilder: (_, child, progress) =>
                    progress == null ? child : fallback,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}
