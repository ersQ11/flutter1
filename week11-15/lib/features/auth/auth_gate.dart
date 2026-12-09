import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_model.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.buildSignedIn});

  final WidgetBuilder buildSignedIn;

  @override
  Widget build(BuildContext context) {
    if (!context.watch<AuthModel>().signedIn) return const LoginScreen();
    return buildSignedIn(context);
  }
}
