import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/logout_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    if (auth.loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: const Text('Home'), actions: const [LogoutButton()]),
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Welcome, ${auth.user?.name ?? auth.user?.$id ?? 'User'}!', style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: () => Navigator.of(context).pushNamed('/notes'), child: const Text('View My Notes'))
        ]),
      ),
    );
  }
}