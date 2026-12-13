import 'dart:async';

import 'package:flutter/material.dart';

import '../models/workout.dart';
import '../routes.dart';
import '../utils/format.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';

enum _MenuAction { edit, delete }

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.args});

  final DetailArgs args;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  static const _headerImage = 'assets/images/header.png';

  late Workout _workout;
  DateTime _now = DateTime.now();
  late final Timer _timer;

  String get _me => widget.args.profile.name;

  @override
  void initState() {
    super.initState();
    _workout = widget.args.workout;
    _timer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => setState(() => _now = DateTime.now()),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _update(Workout workout) {
    setState(() => _workout = workout);
    widget.args.onChanged(workout);
  }

  void _goToProfile() {
    widget.args.onGoToProfile();
    if (mounted) Navigator.pop(context);
  }

  Future<void> _join() async {
    if (!widget.args.profile.hasName) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Add your name in the profile first'),
          action: SnackBarAction(label: 'Profile', onPressed: _goToProfile),
        ),
      );
      return;
    }
    final ok = await confirm(
      context,
      title: 'Join workout?',
      message:
          'Add $_me to "${_workout.title}" on '
          '${formatDate(_workout.startsAt)}?',
      action: 'Join',
    );
    if (!ok || !mounted) return;
    _update(_workout.withParticipant(_me));
  }

  void _leave() => _update(_workout.withoutParticipant(_me));

  Future<void> _edit() async {
    final edited = await Navigator.pushNamed<Workout>(
      context,
      Routes.form,
      arguments: FormArgs(initial: _workout),
    );
    if (edited == null || !mounted) return;
    _update(edited);
  }

  Future<void> _delete() async {
    final ok = await confirm(
      context,
      title: 'Delete workout?',
      message: '"${_workout.title}" will be removed for everyone.',
      action: 'Delete',
    );
    if (!ok || !mounted) return;
    widget.args.onDelete(_workout.id);
    Navigator.pop(context);
  }

  void _onMenu(_MenuAction action) {
    switch (action) {
      case _MenuAction.edit:
        _edit();
      case _MenuAction.delete:
        _delete();
    }
  }

  String _countdownText(Countdown countdown) => switch (countdown) {
    Upcoming(:final left) => 'Starts in ${formatDuration(left)}',
    Started(:final elapsed) => 'Started ${formatDuration(elapsed)} ago',
    Ended() => 'Ended',
  };

  @override
  Widget build(BuildContext context) {
    final joined = widget.args.profile.hasName && _workout.contains(_me);
    final blocked = _workout.isFull || _workout.isPast;
    final VoidCallback? primaryAction = joined
        ? _leave
        : (blocked ? null : _join);

    return Scaffold(
      appBar: AppBar(
        title: Text(_workout.title, overflow: TextOverflow.ellipsis),
        actions: [
          PopupMenuButton<_MenuAction>(
            onSelected: _onMenu,
            itemBuilder: (_) => const [
              PopupMenuItem(value: _MenuAction.edit, child: Text('Edit')),
              PopupMenuItem(value: _MenuAction.delete, child: Text('Delete')),
            ],
          ),
        ],
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            _header(context),
            TabBar(
              tabs: [
                const Tab(text: 'About'),
                Tab(text: 'Participants (${_workout.count})'),
              ],
            ),
            Expanded(
              child: TabBarView(children: [_about(context), _names(context)]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: FilledButton(
            onPressed: primaryAction,
            child: Text(joined ? 'Leave' : (_workout.isFull ? 'Full' : 'Join')),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 180,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            _headerImage,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                ColoredBox(color: scheme.primaryContainer),
          ),
          Center(
            child: CircleAvatar(
              radius: 32,
              backgroundColor: scheme.surface,
              child: Icon(
                _workout.type.icon,
                size: 36,
                color: _workout.type.color(scheme),
              ),
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: Chip(
              avatar: Icon(_workout.type.icon),
              label: Text(_workout.type.label),
            ),
          ),
          Positioned(
            bottom: 12,
            right: 12,
            child: Chip(
              avatar: const Icon(Icons.timer_outlined),
              label: Text(_countdownText(Countdown.of(_workout, _now))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _about(BuildContext context) {
    final (:taken, :free) = _workout.places;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _InfoRow(
          icon: Icons.event,
          label: 'When',
          value:
              '${formatDate(_workout.startsAt)} – '
              '${formatClock(_workout.endsAt.hour, _workout.endsAt.minute)}',
        ),
        _InfoRow(
          icon: _workout.online ? Icons.link : Icons.place_outlined,
          label: _workout.online ? 'Meeting link' : 'Venue',
          value: _workout.venue,
        ),
        _InfoRow(
          icon: Icons.groups_outlined,
          label: 'Places',
          value: '$taken of ${_workout.maxParticipants} taken · $free free',
        ),
        if (_workout.notes case final notes?)
          _InfoRow(icon: Icons.notes, label: 'Notes', value: notes),
      ],
    );
  }

  Widget _names(BuildContext context) {
    final names = _workout.participants;
    if (names.isEmpty) {
      return const EmptyState(
        icon: Icons.group_off_outlined,
        message: 'Nobody has joined yet',
      );
    }
    final theme = Theme.of(context);
    return ListView.builder(
      itemCount: names.length,
      itemBuilder: (context, index) {
        final name = names[index];
        final isMe = name == _me;
        return ListTile(
          selected: isMe,
          selectedTileColor: theme.colorScheme.secondaryContainer,
          title: Text(
            name,
            style: isMe ? const TextStyle(fontWeight: FontWeight.bold) : null,
          ),
          trailing: isMe ? const Text('You') : null,
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.labelMedium),
                Text(value, style: theme.textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
