import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../settings/settings_model.dart';

class CityFilterChip extends StatelessWidget {
  const CityFilterChip(this.city, {super.key});

  final String city;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: InputChip(
          avatar: const Icon(Icons.location_city, size: 18),
          label: Text(city),
          onDeleted: () => context.read<SettingsModel>().setCity(null),
        ),
      ),
    );
  }
}
