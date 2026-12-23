import 'package:flutter/material.dart';
import 'package:sprint_poker/config/app_theme.dart';

const int avatarCount = 25;

class Avatar extends StatelessWidget {
  final String id;
  final double size;

  const Avatar({super.key, required this.id, required this.size});

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Container(
        width: size,
        height: size,
        color: AppColors.line,
        child: Image.asset(
          'assets_pase/images/$id.webp',
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
          errorBuilder: (_, __, ___) => Icon(Icons.person, size: size * 0.6, color: AppColors.muted),
        ),
      ),
    );
  }
}

/// The current avatar with a button that opens the picker.
class AvatarField extends StatelessWidget {
  final String id;
  final ValueChanged<String> onChanged;

  const AvatarField({super.key, required this.id, required this.onChanged});

  Future<void> _pick(BuildContext context) async {
    final picked = await showDialog<String>(context: context, builder: (_) => _AvatarPicker(selected: id));
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Avatar(id: id, size: 64),
        const SizedBox(width: 16),
        OutlinedButton(onPressed: () => _pick(context), child: const Text('Change avatar')),
      ],
    );
  }
}

class _AvatarPicker extends StatelessWidget {
  final String selected;

  const _AvatarPicker({required this.selected});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text('Choose your avatar', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    tooltip: 'Close',
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Flexible(
                child: GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 5,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  children: [
                    for (var i = 1; i <= avatarCount; i++)
                      Semantics(
                        label: 'Avatar $i',
                        selected: '$i' == selected,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.pop(context, '$i'),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: '$i' == selected ? AppColors.brand : Colors.transparent,
                                width: 3,
                              ),
                            ),
                            child: Avatar(id: '$i', size: 64),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
