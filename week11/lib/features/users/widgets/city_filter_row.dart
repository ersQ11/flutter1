import 'package:flutter/material.dart';

class CityFilterRow extends StatelessWidget {
  const CityFilterRow({
    super.key,
    required this.cities,
    required this.selectedCity,
    required this.onChanged,
  });

  final List<String> cities;
  final String? selectedCity;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: DropdownButtonFormField<String>(
      initialValue: selectedCity ?? '',
      decoration: const InputDecoration(labelText: 'City filter'),
      items: [
        const DropdownMenuItem(value: '', child: Text('All cities')),
        for (final city in cities)
          DropdownMenuItem(value: city, child: Text(city)),
      ],
      onChanged: (value) => onChanged(value == '' ? null : value),
    ),
  );
}
