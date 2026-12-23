import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sprint_poker/blocs/init_bloc/init_bloc.dart';
import 'package:sprint_poker/config/app_theme.dart';
import 'package:sprint_poker/model/room_model.dart';
import 'package:sprint_poker/presentation/widgets/avatar.dart';
import 'package:sprint_poker/presentation/widgets/room_effects.dart';
import 'package:sprint_poker/presentation/widgets/vote_summary.dart';

enum _Side { top, bottom, right, left }

/// Positions and sizes for [count] people seated around a rectangular table.
///
/// The table grows when the seats would otherwise be too crowded. When there
/// is still not enough room, the seats are scaled down.
class PokerTableLayout {
  static const Size seatSize = Size(72, 64);
  static const Size cardSize = Size(40, 54);
  static const Size _preferredTable = Size(560, 260);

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
class PokerTable extends StatefulWidget {
  final RoomModel room;
  final int? currentUserId;
  final Stream<RoomEffect> effects;
  final String nextLabel;
  final VoidCallback onReveal;
  final VoidCallback onNext;
  final void Function(User user, ThrowableItem item) onThrow;
  final ValueChanged<User> onNudge;

  const PokerTable({
    super.key,
    required this.room,
    required this.currentUserId,
    required this.effects,
    required this.nextLabel,
    required this.onReveal,
    required this.onNext,
    required this.onThrow,
    required this.onNudge,
  });

  @override
  State<PokerTable> createState() => _PokerTableState();
}

class _PokerTableState extends State<PokerTable> {
  static const _maxFlying = 30;

  late final StreamSubscription<RoomEffect> _subscription;
  final Map<Key, ItemThrown> _flying = {};
  final Map<int, int> _shakes = {};
  bool _celebrating = false;

  List<User> get _users => widget.room.users;
  List<String> get _votes => [for (final user in _users) user.vote];

  @override
  void initState() {
    super.initState();
    _subscription = widget.effects.listen(_onEffect);
  }

  @override
  void didUpdateWidget(PokerTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    final justRevealed = widget.room.revealCard && !oldWidget.room.revealCard;
    if (justRevealed && isUnanimous(_votes) && !MediaQuery.disableAnimationsOf(context)) _celebrating = true;
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  void _onEffect(RoomEffect effect) {
    setState(() {
      switch (effect) {
        case ItemThrown():
          if (_flying.length < _maxFlying) _flying[UniqueKey()] = effect;
        case Nudged():
          _shakes[effect.toUserId] = (_shakes[effect.toUserId] ?? 0) + 1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final revealed = widget.room.revealCard;
    final outliers = revealed ? outlierVotes(_votes) : (highest: null, lowest: null);
    final awards = widget.room.awards;
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = PokerTableLayout.compute(constraints.biggest, _users.length);
        Offset? avatarOf(int userId) {
          final index = _users.indexWhere((user) => user.userId == userId);
          // The avatar sits in the upper part of the seat.
          return index < 0 ? null : layout.seats[index] - Offset(0, 10 * layout.scale);
        }

        final thrown = <Widget>[];
        for (final MapEntry(:key, value: effect) in _flying.entries) {
          final from = avatarOf(effect.fromUserId);
          final to = avatarOf(effect.toUserId);
          if (from == null || to == null) continue;
          thrown.add(ThrownItem(
            key: key,
            item: effect.item,
            from: from,
            to: to,
            onDone: () => setState(() => _flying.remove(key)),
          ));
        }

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Center(child: _buildTable(layout.tableSize, outliers.highest != null || outliers.lowest != null)),
            for (final (i, user) in _users.indexed) ...[
              _place(
                layout.cards[i],
                PokerTableLayout.cardSize,
                layout.scale,
                _VoteCard(
                  vote: user.vote,
                  revealed: revealed,
                  isHighest: user.hasVoted && user.vote == outliers.highest,
                  isLowest: user.hasVoted && user.vote == outliers.lowest,
                ),
              ),
              _place(
                layout.seats[i],
                PokerTableLayout.seatSize,
                layout.scale,
                Shake(
                  count: _shakes[user.userId] ?? 0,
                  child: _Seat(
                    user: user,
                    isMe: user.userId == widget.currentUserId,
                    isFastest: awards?.fastest == user.userId,
                    isClosest: awards?.closest.contains(user.userId) ?? false,
                    canNudge: !revealed && !user.hasVoted,
                    onThrow: (item) => widget.onThrow(user, item),
                    onNudge: () => widget.onNudge(user),
                  ),
                ),
              ),
            ],
            ...thrown,
            if (_celebrating)
              Positioned.fill(
                child: IgnorePointer(child: Confetti(onDone: () => setState(() => _celebrating = false))),
              ),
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

  Widget _buildTable(Size size, bool hasOutliers) {
    return Container(
      width: size.width,
      height: size.height,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.table,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xff45483A), width: 4),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: widget.room.revealCard ? _buildResult(size, hasOutliers) : _buildVoting(size),
        ),
      ),
    );
  }

  Widget _buildResult(Size size, bool hasOutliers) {
    const soft = TextStyle(fontSize: 14, color: Color(0xffC9CABD));
    final narrow = size.width < 360;
    final awards = widget.room.awards;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        VoteSummary(votes: _votes, vertical: narrow),
        if (awards != null) ...[
          const SizedBox(height: 12),
          Flex(
            direction: narrow ? Axis.vertical : Axis.horizontal,
            mainAxisSize: MainAxisSize.min,
            children: [
              _award(_Awards.fastest, 'Fastest', [awards.fastest]),
              if (awards.closest.isNotEmpty) ...[
                SizedBox(width: narrow ? 0 : 20, height: narrow ? 4 : 0),
                _award(_Awards.closest, 'Closest', awards.closest),
              ],
            ],
          ),
        ],
        if (hasOutliers) ...[
          const SizedBox(height: 6),
          SizedBox(
            width: narrow ? 160 : null,
            child: const Text('Highest and lowest, share your thinking first', textAlign: TextAlign.center, style: soft),
          ),
        ],
        if (_isHost) ...[
          const SizedBox(height: 12),
          FilledButton(onPressed: widget.onNext, child: Text(widget.nextLabel)),
        ],
      ],
    );
  }

  bool get _isHost => widget.room.userById(widget.currentUserId)?.isHost ?? false;

  Widget _award(IconData icon, String label, List<int> userIds) {
    final names = [for (final id in userIds) widget.room.userById(id)?.userName].nonNulls.toList();
    if (names.isEmpty) return const SizedBox.shrink();
    final more = names.length > 2 ? ' +${names.length - 2}' : '';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: AppColors.brand),
        const SizedBox(width: 6),
        Text(
          '$label: ${names.take(2).join(', ')}$more',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildVoting(Size size) {
    final voted = _users.where((user) => user.hasVoted).length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$voted of ${_users.length} voted',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
        ),
        const SizedBox(height: 12),
        if (_isHost)
          FilledButton(onPressed: widget.onReveal, child: const Text('Reveal cards'))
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

class _Awards {
  static const fastest = Icons.bolt_rounded;
  static const closest = Icons.gps_fixed_rounded;
}

enum _SeatAction { paper, heart, tomato, nudge }

class _Seat extends StatelessWidget {
  final User user;
  final bool isMe;
  final bool isFastest;
  final bool isClosest;
  final bool canNudge;
  final ValueChanged<ThrowableItem> onThrow;
  final VoidCallback onNudge;

  const _Seat({
    required this.user,
    required this.isMe,
    required this.isFastest,
    required this.isClosest,
    required this.canNudge,
    required this.onThrow,
    required this.onNudge,
  });

  void _onSelected(_SeatAction action) => switch (action) {
        _SeatAction.paper => onThrow(ThrowableItem.paper),
        _SeatAction.heart => onThrow(ThrowableItem.heart),
        _SeatAction.tomato => onThrow(ThrowableItem.tomato),
        _SeatAction.nudge => onNudge(),
      };

  PopupMenuItem<_SeatAction> _item(_SeatAction action, Widget icon, String label) => PopupMenuItem(
        value: action,
        child: Row(children: [icon, const SizedBox(width: 12), Text(label)]),
      );

  @override
  Widget build(BuildContext context) {
    final seat = Opacity(
      opacity: user.online ? 1 : 0.4,
      child: Column(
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
                if (user.isHost)
                  const Positioned(right: -6, bottom: -2, child: _Badge(icon: Icons.star_rounded, label: 'Host')),
                if (isFastest)
                  const Positioned(left: -8, top: -2, child: _Badge(icon: _Awards.fastest, label: 'Fastest vote')),
                if (isClosest)
                  const Positioned(
                      right: -8, top: -2, child: _Badge(icon: _Awards.closest, label: 'Closest to the average')),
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
      ),
    );
    if (isMe) return seat;
    return PopupMenuButton<_SeatAction>(
      tooltip: user.online ? 'Throw something at ${user.userName}' : '${user.userName} is reconnecting',
      enabled: user.online,
      color: AppColors.surface,
      position: PopupMenuPosition.under,
      onSelected: _onSelected,
      itemBuilder: (_) => [
        _item(_SeatAction.paper, const ItemIcon(item: ThrowableItem.paper), 'Throw paper'),
        _item(_SeatAction.heart, const ItemIcon(item: ThrowableItem.heart), 'Send a heart'),
        _item(_SeatAction.tomato, const ItemIcon(item: ThrowableItem.tomato), 'Throw a tomato'),
        if (canNudge) ...[
          const PopupMenuDivider(),
          _item(_SeatAction.nudge, const Icon(Icons.notifications_active_outlined, color: AppColors.ink),
              'Nudge to vote'),
        ],
      ],
      child: seat,
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _Badge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: const BoxDecoration(color: AppColors.ink, shape: BoxShape.circle),
        child: Icon(icon, size: 12, color: AppColors.brand),
      ),
    );
  }
}

/// Empty until the person votes, face down after that, then face up. The
/// highest and lowest cards glow and point up or down.
class _VoteCard extends StatelessWidget {
  final String vote;
  final bool revealed;
  final bool isHighest;
  final bool isLowest;

  const _VoteCard({required this.vote, required this.revealed, required this.isHighest, required this.isLowest});

  @override
  Widget build(BuildContext context) {
    final voted = vote != '-';
    final outlier = isHighest || isLowest;
    final Widget? content;
    if (!voted) {
      content = null;
    } else if (!revealed) {
      content = const Icon(Icons.check_rounded, size: 22, color: AppColors.ink);
    } else if (vote == 'coffee') {
      content = const Icon(Icons.coffee_outlined, size: 22, color: AppColors.ink);
    } else {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isHighest) const Icon(Icons.arrow_upward_rounded, size: 14, semanticLabel: 'Highest'),
          Text(vote, style: const TextStyle(fontSize: 20, height: 1.1, fontWeight: FontWeight.w700)),
          if (isLowest) const Icon(Icons.arrow_downward_rounded, size: 14, semanticLabel: 'Lowest'),
        ],
      );
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: !voted
            ? const Color(0xffEAE8DE)
            : revealed
                ? (outlier ? const Color(0xffFFF3C2) : AppColors.surface)
                : AppColors.brand,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: !voted
              ? const Color(0xffD6D4C7)
              : revealed && !outlier
                  ? AppColors.ink
                  : AppColors.brandDark,
          width: outlier ? 2 : 1.5,
        ),
        boxShadow: [
          if (outlier) const BoxShadow(color: Color(0xB3F5C50F), blurRadius: 14, spreadRadius: 3),
        ],
      ),
      child: content,
    );
  }
}
