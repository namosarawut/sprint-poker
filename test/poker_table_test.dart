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

  test('people are spread over all four sides, outside the table', () {
    const area = Size(1408, 670);
    final layout = PokerTableLayout.compute(area, 8);
    final table = Rect.fromCenter(
      center: area.center(Offset.zero),
      width: layout.tableSize.width,
      height: layout.tableSize.height,
    );

    expect(layout.scale, 1);
    expect(table.width, greaterThan(table.height));
    expect(layout.seats.where((s) => s.dy < table.top), hasLength(3));
    expect(layout.seats.where((s) => s.dy > table.bottom), hasLength(3));
    expect(layout.seats.where((s) => s.dx > table.right), hasLength(1));
    expect(layout.seats.where((s) => s.dx < table.left), hasLength(1));
  });

  test('seats and cards never overlap', () {
    for (final area in areas.values) {
      for (final count in [2, 5, 10, 20, 26]) {
        final layout = PokerTableLayout.compute(area, count);
        final rects = [
          for (final s in layout.seats)
            Rect.fromCenter(
                center: s,
                width: PokerTableLayout.seatSize.width * layout.scale,
                height: PokerTableLayout.seatSize.height * layout.scale),
          for (final c in layout.cards)
            Rect.fromCenter(
                center: c,
                width: PokerTableLayout.cardSize.width * layout.scale,
                height: PokerTableLayout.cardSize.height * layout.scale),
        ];
        for (var i = 0; i < rects.length; i++) {
          for (var j = i + 1; j < rects.length; j++) {
            expect(rects[i].deflate(0.01).overlaps(rects[j]), isFalse, reason: '$area with $count people');
          }
        }
      }
    }
  });
}
