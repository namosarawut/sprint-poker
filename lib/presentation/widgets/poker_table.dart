import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sprint_poker/model/room_model.dart';
import 'package:sprint_poker/model/vote_model.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

/// Positions and sizes for [count] people seated around a round table.
///
/// The table is a circle whenever the space allows it. It only stretches into
/// an oval when the seats would otherwise be too crowded. When there is still
/// not enough room, the seats are scaled down.
class PokerTableLayout {
  static const Size seatSize = Size(72, 64);
  static const Size cardSize = Size(48, 48);

  /// Distance between the centre of a seat and the centre of its card.
  static const double _seatToCard = 62;

  /// Distance between the centre of a card and the edge of the table.
  static const double _cardToTable = 38;
  static const double _gap = 6;
  static const double _minScale = 0.4;

  final double scale;
  final Size tableSize;
  final List<Offset> seats;
  final List<Offset> cards;

  const PokerTableLayout._(this.scale, this.tableSize, this.seats, this.cards);

  factory PokerTableLayout.compute(Size area, int count) {
    final center = area.center(Offset.zero);
    final maxRx = math.max(1.0, (area.width - seatSize.width) / 2);
    final maxRy = math.max(1.0, (area.height - seatSize.height) / 2);

    // Start from a circle, then stretch the longer side only if it is crowded.
    var rx = math.min(maxRx, maxRy);
    var ry = rx;
    // On small screens shrink the seats a little to leave room for the table.
    final maxScale = (area.shortestSide / 420).clamp(_minScale, 1.0);
    var scale = _scaleFor(rx, ry, count, maxScale);
    while (scale < maxScale && (rx < maxRx || ry < maxRy)) {
      rx = math.min(maxRx, rx + 10);
      ry = math.min(maxRy, ry + 10);
      scale = _scaleFor(rx, ry, count, maxScale);
    }

    final cardInset = _seatToCard * scale;
    final tableInset = cardInset + _cardToTable * scale;
    final angles = _evenAngles(rx, ry, count);
    Offset at(double angle, double inset) =>
        center +
        Offset(
          math.max(0, rx - inset) * math.cos(angle),
          math.max(0, ry - inset) * math.sin(angle),
        );

    return PokerTableLayout._(
      scale,
      Size(math.max(0, rx - tableInset) * 2, math.max(0, ry - tableInset) * 2),
      [for (final a in angles) at(a, 0)],
      [for (final a in angles) at(a, cardInset)],
    );
  }

  static double _scaleFor(double rx, double ry, int count, double maxScale) {
    if (count < 2) return maxScale;
    for (var s = maxScale; s > _minScale; s -= 0.05) {
      final inset = _seatToCard * s;
      final seatRoom = _perimeter(rx, ry) / count;
      final cardRoom = _perimeter(math.max(0, rx - inset), math.max(0, ry - inset)) / count;
      if (seatRoom >= (seatSize.width + _gap) * s && cardRoom >= (cardSize.width + _gap) * s) {
        return s;
      }
    }
    return _minScale;
  }

  /// Ramanujan's approximation of the perimeter of an ellipse.
  static double _perimeter(double a, double b) =>
      math.pi * (3 * (a + b) - math.sqrt((3 * a + b) * (a + 3 * b)));

  /// Angles that are evenly spaced along the edge, clockwise from the top.
  static List<double> _evenAngles(double rx, double ry, int count) {
    if (count == 0) return const [];
    const steps = 720;
    const start = -math.pi / 2;
    Offset point(int i) {
      final a = start + 2 * math.pi * i / steps;
      return Offset(rx * math.cos(a), ry * math.sin(a));
    }

    final lengths = <double>[0];
    for (var i = 1; i <= steps; i++) {
      lengths.add(lengths.last + (point(i) - point(i - 1)).distance);
    }

    final angles = <double>[];
    var step = 0;
    for (var i = 0; i < count; i++) {
      final target = lengths.last * i / count;
      while (step < steps && lengths[step] < target) {
        step++;
      }
      angles.add(start + 2 * math.pi * step / steps);
    }
    return angles;
  }
}

/// A round table with everyone in the room seated in a circle around it.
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
    final roomy = size.shortestSide >= 240;
    return Container(
      width: size.width,
      height: size.height,
      decoration: ShapeDecoration(
        shape: const OvalBorder(),
        color: revealCard ? Colors.white : const Color(0xff303224),
      ),
      padding: EdgeInsets.all(size.shortestSide * 0.1),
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
