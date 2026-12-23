import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:sprint_poker/blocs/home_state_cubit/home_state_cubit.dart';
import 'package:sprint_poker/blocs/init_bloc/init_bloc.dart';
import 'package:sprint_poker/config/app_theme.dart';
import 'package:sprint_poker/config/constants.dart';
import 'package:sprint_poker/hlepers/local_storage_helper.dart';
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
  int countRound = 1;
  io.Socket? socket;

  void connect() {
    socket = io.io(baseUrl, <String, dynamic>{
      "transports": ["websocket"],
      "autoConnect": false,
    });
    socket!.connect();
    socket!.onConnect((_) => socket!.on("updateRoom", _onUpdateRoom));
  }

  void _onUpdateRoom(dynamic data) {
    if (!mounted) return;
    final room = RoomModel.fromJson(data);
    final homeState = context.read<HomeStateCubit>();
    if (room.round != countRound) {
      homeState.updateRevalState("false");
      homeState.updatePointBtnState("0");
    }
    countRound = room.round;
    if (room.revealCard) homeState.updateRevalState("true");
    context.read<RoomBloc>().add(UpdateRoomData(room));
  }

  @override
  void initState() {
    super.initState();
    connect();
    LocalStorageHelper.instance.saveString(LocalStorageHelper.voteNumber, "1");
  }

  void _vote(RoomModel room, String value) {
    final userId = int.tryParse(homeStateCubit.state['userIdState'] ?? '') ?? 0;
    context.read<RoomBloc>().add(Vote(room.joinId, userId, value));
    LocalStorageHelper.instance.saveString(LocalStorageHelper.voteNumber, "${voteValues.indexOf(value) + 1}");
    context.read<HomeStateCubit>().updatePointBtnState(value);
  }

  void _startRound(RoomModel room, String link) {
    context.read<RoomBloc>().add(NextRound(room.joinId, link));
    context.read<HomeStateCubit>().updateDropdownValue(link);
  }

  /// The issue after the current one, or the current one again at the end.
  String _nextLink(RoomModel room) {
    final next = room.links.indexOf(room.linkRound) + 1;
    return next > 0 && next < room.links.length ? room.links[next] : room.linkRound;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<RoomBloc, PokerState>(
          builder: (context, state) {
            if (state is! DataLoaded) return const _Connecting();
            final room = state.room;
            final isHost = homeStateCubit.state['isHostState'] == "true";
            final nextLink = _nextLink(room);
            return BlocBuilder<HomeStateCubit, Map<String, String>>(
              builder: (context, homeState) => Column(
                children: [
                  _RoomBar(room: room),
                  _IssueBar(room: room, isHost: isHost, onSelect: (link) => _startRound(room, link)),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        child: Container(
                          // Keep the table usable on short screens by letting it scroll.
                          height: math.max(400, constraints.maxHeight),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          child: PokerTable(
                            users: room.users,
                            currentUserId: int.tryParse(homeStateCubit.state['userIdState'] ?? ''),
                            revealCard: room.revealCard,
                            isHost: isHost,
                            nextLabel: nextLink == room.linkRound ? 'Vote again' : 'Next issue',
                            onReveal: () => context.read<RoomBloc>().add(RevealCards(room.joinId)),
                            onNext: () => _startRound(room, nextLink),
                          ),
                        ),
                      ),
                    ),
                  ),
                  VoteHand(
                    selected: homeState['pointBtnState'],
                    enabled: !room.revealCard,
                    onVote: (value) => _vote(room, value),
                  ),
                ],
              ),
            );
          },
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
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invite link copied')));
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
              if (hasLink)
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

/// Shown until the room arrives. After a while it explains what may be wrong,
/// because the server gives no answer for a room that does not exist.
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
    _timer = Timer(const Duration(seconds: 8), () => setState(() => _slow = true));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox.square(
              dimension: 40,
              child: CircularProgressIndicator(strokeWidth: 4, color: AppColors.brand),
            ),
            const SizedBox(height: 24),
            const Text('Connecting to the room', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            if (_slow) ...[
              const SizedBox(height: 8),
              const Text(
                'The server can take up to a minute to wake up. If this page stays here longer, '
                'the room has probably ended.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, height: 1.5, color: AppColors.muted),
              ),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () => html.window.location.assign('${html.window.location.origin}'),
                child: const Text('Create a new room'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
