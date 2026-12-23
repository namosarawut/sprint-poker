import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint_poker/presentation/widgets/poker_table.dart';

void main() {
  const areas = {
    'desktop': Size(1408, 670),
    'laptop': Size(992, 540),
    'phone': Size(358, 480),
    'short': Size(800, 420),
  };

  for (final entry in areas.entries) {
    for (final count in [1, 2, 5, 12, 20, 26, 40]) {
      test('$count people stay inside the ${entry.key} area', () {
        final layout = PokerTableLayout.compute(entry.value, count);
        final area = (Offset.zero & entry.value).inflate(0.01);

        expect(layout.seats, hasLength(count));
        expect(layout.cards, hasLength(count));
        expect(layout.tableSize.shortestSide, greaterThan(100));
        for (final seat in layout.seats) {
          final rect = Rect.fromCenter(
            center: seat,
            width: PokerTableLayout.seatSize.width * layout.scale,
            height: PokerTableLayout.seatSize.height * layout.scale,
          );
          expect(area.contains(rect.topLeft) && area.contains(rect.bottomRight), isTrue);
        }
      });
    }
  }

  test('people sit on a true circle, evenly spaced, when there is room', () {
    const area = Size(1408, 670);
    final layout = PokerTableLayout.compute(area, 8);
    final center = area.center(Offset.zero);
    final radius = (layout.seats.first - center).distance;

    expect(layout.scale, 1);
    expect(layout.tableSize.width, closeTo(layout.tableSize.height, 0.01));
    for (var i = 0; i < 8; i++) {
      expect((layout.seats[i] - center).distance, closeTo(radius, 0.01));
      final next = layout.seats[(i + 1) % 8];
      expect((next - layout.seats[i]).distance, closeTo(2 * radius * math.sin(math.pi / 8), 4));
    }
  });

  test('neighbours do not overlap in a normal sized team', () {
    for (final area in areas.values) {
      final layout = PokerTableLayout.compute(area, 10);
      for (var i = 0; i < 10; i++) {
        final next = (i + 1) % 10;
        expect((layout.cards[i] - layout.cards[next]).distance,
            greaterThanOrEqualTo(PokerTableLayout.cardSize.width * layout.scale));
      }
    }
  });
}
