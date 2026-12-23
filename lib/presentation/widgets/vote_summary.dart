import 'package:flutter/material.dart';
import 'package:sprint_poker/config/app_theme.dart';
import 'package:sprint_poker/model/vote_model.dart';

/// Counts the numeric votes, lowest first. Coffee and missing votes are left out.
List<VoteData> summarizeVotes(List<String> votes) {
  final counts = <int, int>{};
  for (final vote in votes) {
    final value = int.tryParse(vote);
    if (value != null) counts[value] = (counts[value] ?? 0) + 1;
  }
  final values = counts.keys.toList()..sort();
  return [for (final value in values) VoteData('$value', counts[value]!)];
}

/// Whether at least two people voted a number and all of them picked the same.
bool isUnanimous(List<String> votes) {
  final summary = summarizeVotes(votes);
  return summary.length == 1 && summary.first.count > 1;
}

/// The highest and lowest votes, which are worth hearing about first. A vote
/// that more than half of the people share is not an outlier.
({String? highest, String? lowest}) outlierVotes(List<String> votes) {
  final summary = summarizeVotes(votes);
  if (summary.length < 2) return (highest: null, lowest: null);
  final people = summary.fold(0, (sum, v) => sum + v.count);
  String? unlessMajority(VoteData v) => v.count * 2 > people ? null : v.vote;
  return (highest: unlessMajority(summary.last), lowest: unlessMajority(summary.first));
}

String averageVote(List<VoteData> summary) {
  final people = summary.fold(0, (sum, v) => sum + v.count);
  final total = summary.fold(0, (sum, v) => sum + int.parse(v.vote) * v.count);
  final average = total / people;
  return average == average.roundToDouble() ? '${average.round()}' : average.toStringAsFixed(1);
}

/// The average and how many people picked each card.
class VoteSummary extends StatelessWidget {
  final List<String> votes;
  final bool vertical;

  const VoteSummary({super.key, required this.votes, required this.vertical});

  @override
  Widget build(BuildContext context) {
    final summary = summarizeVotes(votes);
    if (summary.isEmpty) {
      return const Text('No votes this round', style: TextStyle(fontSize: 18, color: Colors.white));
    }
    final most = summary.map((v) => v.count).reduce((a, b) => a > b ? a : b);
    final average = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          averageVote(summary),
          style: const TextStyle(fontSize: 52, height: 1.1, fontWeight: FontWeight.w700, color: AppColors.brand),
        ),
        if (isUnanimous(votes))
          const Text(
            'ใจตรงกัน!',
            style: TextStyle(fontSize: 22, height: 1.5, fontWeight: FontWeight.w700, color: Colors.white),
          )
        else
          const Text('Average', style: TextStyle(fontSize: 14, color: Color(0xffC9CABD))),
      ],
    );
    final bars = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final v in summary)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${v.count}', style: const TextStyle(fontSize: 13, color: Color(0xffC9CABD))),
                const SizedBox(height: 4),
                Container(
                  width: 28,
                  height: 12 + 44 * v.count / most,
                  decoration: BoxDecoration(
                    color: v.count == most ? AppColors.brand : const Color(0xff7C7F6C),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  v.vote,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ],
            ),
          ),
      ],
    );
    return Flex(
      direction: vertical ? Axis.vertical : Axis.horizontal,
      mainAxisSize: MainAxisSize.min,
      children: [average, SizedBox(width: vertical ? 0 : 40, height: vertical ? 16 : 0), bars],
    );
  }
}
