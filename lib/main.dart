import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'services/storage_service.dart';
import 'screens/homePage.dart';

void main() => runApp(const FinanceApp());

class FinanceApp extends StatelessWidget {
  const FinanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spent+',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const SessionGate(),
    );
  }
}

class SessionGate extends StatefulWidget {
  const SessionGate({super.key});

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  final StorageService _storage = StorageService();
  bool _checking = true;
  AppData? _data;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final loaded = await _storage.load();
    setState(() {
      _data = loaded;
      _checking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final hasUser = _data != null && _data!.user.name.isNotEmpty;

    if (hasUser) {
      return HomePage(appData: _data!);
    }

    return const HomeScreen();
  }
}