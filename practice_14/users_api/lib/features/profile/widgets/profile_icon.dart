import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../profile_model.dart';

class ProfileIcon extends StatelessWidget {
  const ProfileIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final avatar = context.watch<ProfileModel>().avatar;
    if (avatar == null) return const Icon(Icons.account_circle);
    return CircleAvatar(radius: 14, foregroundImage: FileImage(avatar));
  }
}
