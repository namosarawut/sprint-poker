import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprint_poker/blocs/init_bloc/init_bloc.dart';
import 'package:sprint_poker/config/app_theme.dart';
import 'package:sprint_poker/hlepers/validators.dart';
import 'package:sprint_poker/model/room_model.dart';
import 'package:sprint_poker/presentation/widgets/brand.dart';
import 'package:sprint_poker/presentation/widgets/poker_table.dart';
import 'package:sprint_poker/presentation/widgets/vote_hand.dart';
import 'package:universal_html/html.dart' as html;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final StreamSubscription<RoomEffect> _effects;

  /// Who last nudged me, and in which round.
  ({String name, int round})? _nudge;

  @override
  void initState() {
    super.initState();
    _effects = context.read<RoomBloc>().effects.listen(_onEffect);
  }

  @override
  void dispose() {
    _effects.cancel();
    super.dispose();
  }

  void _onEffect(RoomEffect effect) {
    final state = context.read<RoomBloc>().state;
    final room = state.room;
    if (effect is! Nudged || effect.toUserId != state.myId || room == null) return;
    final name = room.userById(effect.fromUserId)?.userName ?? 'Your team';
    setState(() => _nudge = (name: name, round: room.round));
  }

  /// The issue after the current one, or the current one again at the end.
  String _nextLink(RoomModel room) {
    final next = room.links.indexOf(room.linkRound) + 1;
    return next > 0 && next < room.links.length ? room.links[next] : room.linkRound;
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<RoomBloc>();
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<RoomBloc, PokerState>(
          builder: (context, state) {
            if (state.problem != null) return _Problem(problem: state.problem!);
            final room = state.room;
            if (room == null) return const _Connecting();
            final isHost = state.me?.isHost ?? false;
            final nextLink = _nextLink(room);
            return Column(
              children: [
                _RoomBar(room: room),
                if (!state.connected) const _OfflineBar(),
                _IssueBar(room: room, isHost: isHost, onSelect: (link) => bloc.add(NextRound(link))),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      child: Container(
                        // Keep the table usable on short screens by letting it scroll.
                        height: math.max(400, constraints.maxHeight),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: PokerTable(
                          room: room,
                          currentUserId: state.myId,
                          effects: bloc.effects,
                          nextLabel: nextLink == room.linkRound ? 'Vote again' : 'Next issue',
                          onReveal: () => bloc.add(const RevealCards()),
                          onNext: () => bloc.add(NextRound(nextLink)),
                          onThrow: (user, item) => bloc.add(ThrowItem(user.userId, item)),
                          onNudge: (user) => bloc.add(Nudge(user.userId)),
                        ),
                      ),
                    ),
                  ),
                ),
                VoteHand(
                  selected: state.myVote,
                  revealed: room.revealCard,
                  connected: state.connected,
                  nudgedBy: _nudge?.round == room.round ? _nudge?.name : null,
                  onVote: (value) => bloc.add(Vote(value)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OfflineBar extends StatelessWidget {
  const _OfflineBar();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        color: AppColors.ink,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: const Text(
          'Connection lost. Taking you back to your seat…',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: Colors.white),
        ),
      ),
    );
  }
}

class _RoomBar extends StatelessWidget {
  final RoomModel room;

  const _RoomBar({required this.room});

  void _copyInvite(BuildContext context) {
    Clipboard.setData(ClipboardData(text: '${html.window.location.origin}/?roomId=${room.joinId}'));
    final side = math.max(16.0, (MediaQuery.sizeOf(context).width - 280) / 2);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Text('Invite link copied', textAlign: TextAlign.center),
      // Above the cards, so it never covers them.
      margin: EdgeInsets.fromLTRB(side, 0, side, 148),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 700;
    return Container(
      height: 64,
      padding: EdgeInsets.symmetric(horizontal: wide ? 24 : 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          const BrandLogo(showName: false),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  room.roomName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 18, height: 1.2, fontWeight: FontWeight.w700),
                ),
                Text(
                  'Round ${room.round}, ${room.users.length} ${room.users.length == 1 ? 'person' : 'people'}',
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton.icon(
            onPressed: () => _copyInvite(context),
            icon: const Icon(Icons.link, size: 18),
            label: Text(wide ? 'Copy invite link' : 'Invite'),
          ),
        ],
      ),
    );
  }
}

class _IssueBar extends StatelessWidget {
  final RoomModel room;
  final bool isHost;
  final ValueChanged<String> onSelect;

  const _IssueBar({required this.room, required this.isHost, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final hasLink = room.linkRound.isNotEmpty;
    if (!hasLink && room.links.length < 2) return const SizedBox(height: 16);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 640),
          height: 48,
          padding: const EdgeInsets.only(left: 16, right: 4),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              const Text('Issue', style: TextStyle(fontSize: 14, color: AppColors.muted)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  shortIssueName(room.linkRound),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
              if (isWebLink(room.linkRound))
                IconButton(
                  tooltip: 'Open issue in a new tab',
                  onPressed: () => html.window.open(room.linkRound, '_blank'),
                  icon: const Icon(Icons.open_in_new, size: 18),
                ),
              if (isHost && room.links.length > 1)
                PopupMenuButton<String>(
                  tooltip: 'Choose another issue',
                  icon: const Icon(Icons.expand_more),
                  color: AppColors.surface,
                  constraints: const BoxConstraints(maxWidth: 480),
                  onSelected: onSelect,
                  itemBuilder: (_) => [
                    for (final link in room.links)
                      CheckedPopupMenuItem(
                        value: link,
                        checked: link == room.linkRound,
                        child: Text(shortIssueName(link), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown until the room arrives.
class _Connecting extends StatefulWidget {
  const _Connecting();

  @override
  State<_Connecting> createState() => _ConnectingState();
}

class _ConnectingState extends State<_Connecting> {
  late final Timer _timer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 5), () => setState(() => _slow = true));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _Message(
      icon: const SizedBox.square(
        dimension: 40,
        child: CircularProgressIndicator(strokeWidth: 4, color: AppColors.brand),
      ),
      title: 'Connecting to the room',
      body: _slow ? 'The server is waking up. This can take up to a minute.' : null,
    );
  }
}

class _Problem extends StatelessWidget {
  final RoomProblem problem;

  const _Problem({required this.problem});

  @override
  Widget build(BuildContext context) {
    final (title, body) = switch (problem) {
      RoomProblem.notFound => ('This room has ended', 'Ask the host for a new link, or create a room yourself.'),
      RoomProblem.full => ('This room is full', 'Ask the host to make space, or create another room.'),
      RoomProblem.replaced => ('You opened this room in another tab', 'Carry on there. You can close this tab.'),
      RoomProblem.failed => ('The room could not be opened', 'Check the details and try again.'),
    };
    return _Message(
      icon: const BrandLogo(showName: false),
      title: title,
      body: body,
      action: problem == RoomProblem.replaced
          ? null
          : FilledButton(
              onPressed: () => html.window.location.assign('${html.window.location.origin}/'),
              child: const Text('Create a room'),
            ),
    );
  }
}

class _Message extends StatelessWidget {
  final Widget icon;
  final String title;
  final String? body;
  final Widget? action;

  const _Message({required this.icon, required this.title, this.body, this.action});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            if (body != null) ...[
              const SizedBox(height: 8),
              Text(
                body!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, height: 1.5, color: AppColors.muted),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 24), action!],
          ],
        ),
      ),
    );
  }
}
