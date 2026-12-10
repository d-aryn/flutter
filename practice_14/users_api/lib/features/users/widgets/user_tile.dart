import 'package:flutter/material.dart';

import '../user.dart';
import '../user_detail_screen.dart';

/// One row of the list: id, name, email · city. Tap → the detail screen.
class UserTile extends StatelessWidget {
  const UserTile(this.user, {super.key});

  final User user;

  @override
  Widget build(BuildContext context) {
    final u = user;
    return ListTile(
      leading: CircleAvatar(child: Text('${u.id}')),
      title: Text(u.name),
      subtitle: Text(
        [u.email, u.address.city].where((s) => s.isNotEmpty).join(' · '),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => UserDetailScreen(u))),
    );
  }
}
