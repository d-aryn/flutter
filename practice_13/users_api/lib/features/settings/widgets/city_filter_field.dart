import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../users/users_model.dart';
import '../settings_model.dart';

/// The city filter: cities from the loaded users. The saved one stays in the
/// list even before the users arrive, so the dropdown never gets an unknown
/// value.
class CityFilterField extends StatelessWidget {
  const CityFilterField({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final users = context.watch<UsersModel>().items;
    final cities = <String>{
      for (final u in users)
        if (u.address.city.isNotEmpty) u.address.city,
      ?settings.city,
    }.toList()..sort();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: DropdownButtonFormField<String?>(
        initialValue: settings.city,
        decoration: const InputDecoration(
          labelText: 'City filter',
          prefixIcon: Icon(Icons.location_city),
        ),
        items: [
          const DropdownMenuItem(child: Text('All cities')),
          for (final c in cities) DropdownMenuItem(value: c, child: Text(c)),
        ],
        onChanged: settings.setCity,
      ),
    );
  }
}
