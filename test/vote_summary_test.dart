import 'package:flutter_test/flutter_test.dart';
import 'package:sprint_poker/hlepers/validators.dart';
import 'package:sprint_poker/presentation/widgets/vote_summary.dart';

void main() {
  test('counts numeric votes only, lowest first', () {
    final summary = summarizeVotes(['5', '3', 'coffee', '-', '5']);
    expect([for (final v in summary) '${v.vote}x${v.count}'], ['3x1', '5x2']);
    expect(averageVote(summary), '4.3');
  });

  test('a whole average has no decimals', () {
    expect(averageVote(summarizeVotes(['3', '5'])), '4');
  });

  test('issue links are split on commas and lines', () {
    expect(parseIssueLinks('https://a/1, https://a/2\n\nhttps://a/3\n'), ['https://a/1', 'https://a/2', 'https://a/3']);
    expect(parseIssueLinks('  '), ['']);
  });

  test('issue names keep the part that tells issues apart', () {
    expect(shortIssueName('https://jira.example.com/browse/PAY-101'), 'browse/PAY-101');
    expect(shortIssueName('https://github.com/a/b/issues/12'), 'issues/12');
    expect(shortIssueName('https://example.com'), 'example.com');
    expect(shortIssueName('Login page'), 'Login page');
  });

  test('a vote is unanimous when two or more people agree', () {
    expect(isUnanimous(['5', '5', 'coffee', '-']), isTrue);
    expect(isUnanimous(['5', '3']), isFalse);
    expect(isUnanimous(['5', '-']), isFalse);
  });

  test('outliers are the highest and lowest votes, unless most people agree on one', () {
    expect(outlierVotes(['2', '5', '5', '8']), (highest: '8', lowest: '2'));
    expect(outlierVotes(['3', '3', '3', '8']), (highest: '8', lowest: null));
    expect(outlierVotes(['5', '5']), (highest: null, lowest: null));
  });

  test('only web pages can be opened as issues', () {
    expect(isWebLink('https://jira.example.com/browse/PAY-101'), isTrue);
    expect(isWebLink('javascript:alert(1)'), isFalse);
    expect(isWebLink('Login page'), isFalse);
  });
}
