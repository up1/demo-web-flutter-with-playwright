import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'auth/auth_api.dart';
import 'pages/login_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Build the semantics tree from the start so Playwright can find elements
  // without clicking the hidden "Enable accessibility" placeholder.
  SemanticsBinding.instance.ensureSemantics();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Web Login',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: LoginPage(api: AuthApi()),
    );
  }
}
