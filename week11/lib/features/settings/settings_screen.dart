import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../auth/auth_model.dart';
import '../profile/profile_screen.dart';
import '../users/widgets/city_filter_row.dart';
import 'about_screen.dart';
import 'settings_model.dart';

part 'settings_screen_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.cities});

  final List<String> cities;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}
