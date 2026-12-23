import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sprint_poker/config/app_theme.dart';
import 'package:sprint_poker/model/room_model.dart';
import 'package:sprint_poker/presentation/widgets/avatar.dart';
import 'package:sprint_poker/presentation/widgets/vote_summary.dart';

enum _Side { top, bottom, right, left }

/// Positions and sizes for [count] people seated around a rectangular table.
///
/// The table grows when the seats would otherwise be too crowded. When there
/// is still not enough room, the seats are scaled down.
class PokerTableLayout {
  static const Size seatSize = Size(72, 64);
  static const Size cardSize = Size(40, 54);
  static const Size _preferredTable = Size(560, 240);

  /// Space between the table, the cards and the seats.
  static const double _gap = 8;
  static const double _minScale = 0.4;

  final double scale;
  final Size tableSize;
  final List<Offset> seats;
  final List<Offset> cards;

  const PokerTableLayout._(this.scale, this.tableSize, this.seats, this.cards);

  factory PokerTableLayout.compute(Size area, int count) {
    // On small screens shrink the seats a little to leave room for the table.
    var scale = (area.shortestSide / 420).clamp(_minScale, 1.0);
    var table = _tableFor(area, scale, count);
    while (table == null && scale > _minScale) {
      scale = math.max(_minScale, scale - 0.05);
      table = _tableFor(area, scale, count);
    }
    final size = table ?? _maxTable(area, scale);

    final sides = _assignSides(size, count);
    final perSide = {for (final side in _Side.values) side: sides.where((s) => s == side).length};
    final placed = {for (final side in _Side.values) side: 0};
    final rect = Rect.fromCenter(center: area.center(Offset.zero), width: size.width, height: size.height);
    final cardOutX = (_gap + cardSize.width / 2) * scale;
    final cardOutY = (_gap + cardSize.height / 2) * scale;
    final seatOutX = (_gap * 2 + cardSize.width + seatSize.width / 2) * scale;
    final seatOutY = (_gap * 2 + cardSize.height + seatSize.height / 2) * scale;

    final seats = <Offset>[];
    final cards = <Offset>[];
    for (final side in sides) {
      final along = (placed[side]! + 0.5) / perSide[side]!;
      placed[side] = placed[side]! + 1;
      final x = rect.left + rect.width * along;
      final y = rect.top + rect.height * along;
      switch (side) {
        case _Side.top:
          cards.add(Offset(x, rect.top - cardOutY));
          seats.add(Offset(x, rect.top - seatOutY));
        case _Side.bottom:
          cards.add(Offset(x, rect.bottom + cardOutY));
          seats.add(Offset(x, rect.bottom + seatOutY));
        case _Side.right:
          cards.add(Offset(rect.right + cardOutX, y));
          seats.add(Offset(rect.right + seatOutX, y));
        case _Side.left:
          cards.add(Offset(rect.left - cardOutX, y));
          seats.add(Offset(rect.left - seatOutX, y));
      }
    }
    return PokerTableLayout._(scale, size, seats, cards);
  }

  static Size _maxTable(Size area, double scale) => Size(
        math.max(0, area.width - 2 * (_gap * 2 + cardSize.width + seatSize.width) * scale),
        math.max(0, area.height - 2 * (_gap * 2 + cardSize.height + seatSize.height) * scale),
      );

  /// The smallest table that fits everyone at [scale], or null if none does.
  static Size? _tableFor(Size area, double scale, int count) {
    final max = _maxTable(area, scale);
    var width = math.min(max.width, _preferredTable.width);
    var height = math.min(max.height, _preferredTable.height);
    while (!_fits(Size(width, height), scale, count)) {
      if (width < max.width) {
        width = math.min(max.width, width + 10);
      } else if (height < max.height) {
        height = math.min(max.height, height + 10);
      } else {
        return null;
      }
    }
    return Size(width, height);
  }

  static bool _fits(Size table, double scale, int count) {
    final sides = _assignSides(table, count);
    return _Side.values.every((side) {
      final people = sides.where((s) => s == side).length;
      final horizontal = side == _Side.top || side == _Side.bottom;
      final needed = (horizontal ? seatSize.width : seatSize.height) + _gap;
      return people * needed * scale <= (horizontal ? table.width : table.height);
    });
  }

  /// Seats people one at a time on the side with the most room left, so nobody
  /// changes side when someone else joins, unless the table has to grow.
  static List<_Side> _assignSides(Size table, int count) {
    final people = {for (final side in _Side.values) side: 0};
    double room(_Side side) =>
        (side == _Side.top || side == _Side.bottom ? table.width : table.height) / (people[side]! + 1);

    return List.generate(count, (_) {
      final side = _Side.values.reduce((best, side) => room(side) > room(best) ? side : best);
      people[side] = people[side]! + 1;
      return side;
    });
  }
}

/// A rectangular table with everyone in the room seated around it.
class PokerTable extends StatelessWidget {
  final List<User> users;
  final int? currentUserId;
  final bool revealCard;
  final bool isHost;
  final String nextLabel;
  final VoidCallback onReveal;
  final VoidCallback onNext;

  const PokerTable({
    super.key,
    required this.users,
    required this.currentUserId,
    required this.revealCard,
    required this.isHost,
    required this.nextLabel,
    required this.onReveal,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = PokerTableLayout.compute(constraints.biggest, users.length);
        return Stack(
          children: [
            Center(child: _buildTable(layout.tableSize)),
            for (var i = 0; i < users.length; i++) ...[
              _place(layout.cards[i], PokerTableLayout.cardSize, layout.scale,
                  _VoteCard(vote: users[i].vote, revealed: revealCard)),
              _place(layout.seats[i], PokerTableLayout.seatSize, layout.scale,
                  _Seat(user: users[i], isMe: users[i].userId == currentUserId)),
            ],
          ],
        );
      },
    );
  }

  Widget _place(Offset center, Size size, double scale, Widget child) {
    final scaled = size * scale;
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      left: center.dx - scaled.width / 2,
      top: center.dy - scaled.height / 2,
      width: scaled.width,
      height: scaled.height,
      child: FittedBox(child: SizedBox.fromSize(size: size, child: child)),
    );
  }

  Widget _buildTable(Size size) {
    return Container(
      width: size.width,
      height: size.height,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.table,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xff45483A), width: 4),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: revealCard ? _buildResult(size) : _buildVoting(size),
        ),
      ),
    );
  }

  Widget _buildResult(Size size) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        VoteSummary(votes: [for (final user in users) user.vote], vertical: size.width < 360),
        if (isHost) ...[
          const SizedBox(height: 20),
          FilledButton(onPressed: onNext, child: Text(nextLabel)),
        ],
      ],
    );
  }

  Widget _buildVoting(Size size) {
    final voted = users.where((user) => user.vote != '-').length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$voted of ${users.length} voted',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
        ),
        const SizedBox(height: 12),
        if (isHost)
          FilledButton(onPressed: onReveal, child: const Text('Reveal cards'))
        else
          SizedBox(
            width: size.width < 360 ? 130 : null,
            child: const Text(
              'The host will reveal the cards',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Color(0xffC9CABD)),
            ),
          ),
      ],
    );
  }
}

class _Seat extends StatelessWidget {
  final User user;
  final bool isMe;

  const _Seat({required this.user, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox.square(
          dimension: 44,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: isMe ? AppColors.brand : AppColors.line, width: isMe ? 3 : 1),
                ),
                child: Avatar(id: user.imgSelect, size: 44),
              ),
              if (user.position == 'host')
                Positioned(
                  right: -6,
                  bottom: -2,
                  child: Tooltip(
                    message: 'Host',
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(color: AppColors.ink, shape: BoxShape.circle),
                      child: const Icon(Icons.star_rounded, size: 12, color: AppColors.brand),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: Text(
            user.userName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, height: 1.5, fontWeight: isMe ? FontWeight.w700 : FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

/// Empty until the person votes, face down after that, then face up.
class _VoteCard extends StatelessWidget {
  final String vote;
  final bool revealed;

  const _VoteCard({required this.vote, required this.revealed});

  @override
  Widget build(BuildContext context) {
    final voted = vote != '-';
    final Widget? content;
    if (!voted) {
      content = null;
    } else if (!revealed) {
      content = const Icon(Icons.check_rounded, size: 22, color: AppColors.ink);
    } else if (vote == 'coffee') {
      content = const Icon(Icons.coffee_outlined, size: 22, color: AppColors.ink);
    } else {
      content = Text(vote, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700));
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: !voted
            ? const Color(0xffEAE8DE)
            : revealed
                ? AppColors.surface
                : AppColors.brand,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: !voted
              ? const Color(0xffD6D4C7)
              : revealed
                  ? AppColors.ink
                  : AppColors.brandDark,
          width: 1.5,
        ),
      ),
      child: content,
    );
  }
}
