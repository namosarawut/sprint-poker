import 'package:flutter/material.dart';
import 'package:sprint_poker/config/app_theme.dart';

const List<String> voteValues = ["1", "2", "3", "5", "8", "coffee"];

/// The cards the current person can play, along the bottom of the room.
class VoteHand extends StatelessWidget {
  final String? selected;
  final bool revealed;
  final bool connected;
  final String? nudgedBy;
  final ValueChanged<String> onVote;

  const VoteHand({
    super.key,
    required this.selected,
    required this.revealed,
    required this.connected,
    this.nudgedBy,
    required this.onVote,
  });

  @override
  Widget build(BuildContext context) {
    final picked = voteValues.contains(selected);
    final enabled = connected && !revealed;
    final nudged = nudgedBy != null && !revealed && !picked;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Column(
        children: [
          Text(
            revealed
                ? 'Voting is closed for this round'
                : picked
                    ? 'You can change your card until the reveal'
                    : nudged
                        ? '$nudgedBy is waiting for your card'
                        : 'Pick your card',
            style: TextStyle(
              fontSize: 14,
              color: nudged ? AppColors.ink : AppColors.muted,
              fontWeight: nudged ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final value in voteValues)
                  _HandCard(
                    value: value,
                    selected: value == selected,
                    onTap: enabled ? () => onVote(value) : null,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HandCard extends StatelessWidget {
  final String value;
  final bool selected;
  final VoidCallback? onTap;

  const _HandCard({required this.value, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = onTap == null && !selected ? AppColors.muted : AppColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: value == 'coffee' ? 'Coffee break' : 'Vote $value',
      excludeSemantics: true,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 50,
        height: 70,
        margin: EdgeInsets.fromLTRB(4, selected ? 0 : 8, 4, selected ? 8 : 0),
        child: Material(
          color: selected
              ? AppColors.brand
              : onTap == null
                  ? AppColors.background
                  : AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: selected ? AppColors.brandDark : const Color(0xffC9C7BA), width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Center(
              child: value == 'coffee'
                  ? Icon(Icons.coffee_outlined, color: color, size: 24)
                  : Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: color)),
            ),
          ),
        ),
      ),
    );
  }
}
