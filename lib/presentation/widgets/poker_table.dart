import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sprint_poker/model/room_model.dart';
import 'package:sprint_poker/model/vote_model.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

enum _Side { top, bottom, right, left }

/// Positions and sizes for [count] people seated around a rectangular table.
///
/// The table grows when the seats would otherwise be too crowded. When there
/// is still not enough room, the seats are scaled down.
class PokerTableLayout {
  static const Size seatSize = Size(72, 64);
  static const Size cardSize = Size(48, 48);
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
    final cardOut = (_gap + cardSize.height / 2) * scale;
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
          cards.add(Offset(x, rect.top - cardOut));
          seats.add(Offset(x, rect.top - seatOutY));
        case _Side.bottom:
          cards.add(Offset(x, rect.bottom + cardOut));
          seats.add(Offset(x, rect.bottom + seatOutY));
        case _Side.right:
          cards.add(Offset(rect.right + cardOut, y));
          seats.add(Offset(rect.right + seatOutX, y));
        case _Side.left:
          cards.add(Offset(rect.left - cardOut, y));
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
  final bool revealCard;
  final bool isHost;
  final List<VoteData> voteData;
  final VoidCallback onReveal;

  const PokerTable({
    super.key,
    required this.users,
    required this.revealCard,
    required this.isHost,
    required this.voteData,
    required this.onReveal,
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
              _place(layout.cards[i], PokerTableLayout.cardSize, layout.scale, _buildCard(users[i].vote)),
              _place(layout.seats[i], PokerTableLayout.seatSize, layout.scale, _buildSeat(users[i])),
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
    final roomy = size.shortestSide >= 200;
    return Container(
      width: size.width,
      height: size.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: revealCard ? Colors.white : const Color(0xff303224),
      ),
      padding: const EdgeInsets.all(12),
      child: revealCard
          ? SfCircularChart(
              margin: EdgeInsets.zero,
              title: roomy ? const ChartTitle(text: 'Vote Summary') : const ChartTitle(),
              legend: Legend(isVisible: roomy, position: LegendPosition.bottom),
              series: <CircularSeries>[
                PieSeries<VoteData, String>(
                  dataSource: voteData,
                  xValueMapper: (VoteData data, _) => data.vote,
                  yValueMapper: (VoteData data, _) => data.count,
                  dataLabelMapper: (VoteData data, _) => '${data.vote}: ${data.count}',
                  dataLabelSettings: const DataLabelSettings(isVisible: true),
                ),
              ],
            )
          : isHost
              ? Center(
                  child: GestureDetector(
                    onTap: onReveal,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 200),
                      height: 50,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(50),
                        color: Colors.grey,
                      ),
                      child: const Text(
                        "Open",
                        style: TextStyle(
                          fontSize: 18,
                          color: Color(0xff303224),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                )
              : null,
    );
  }

  Widget _buildSeat(User user) {
    return Column(
      children: [
        Container(
          height: 44,
          width: 44,
          decoration: BoxDecoration(
            color: Colors.white30,
            shape: BoxShape.circle,
            image: DecorationImage(
              image: NetworkImage('assets_pase/images/${user.imgSelect}.png'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Expanded(
          child: Text(
            user.userName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xff303224),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCard(String vote) {
    const style = TextStyle(color: Colors.white);
    final Widget content;
    if (!revealCard) {
      content = Text(vote == "-" ? "" : "Voted", style: style);
    } else if (vote == "coffee") {
      content = const Icon(Icons.coffee, color: Colors.white, size: 30);
    } else {
      content = Text(vote, style: style);
    }
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xff303224),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: content,
    );
  }
}
