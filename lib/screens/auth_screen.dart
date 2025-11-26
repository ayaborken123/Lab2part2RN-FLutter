import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _isLogin = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() { _loading = true; _error = null; });
    final auth = Provider.of<AuthProvider>(context, listen: false);
    bool ok;
    if (_isLogin) {
      ok = await auth.login(_email.text.trim(), _password.text);
    } else {
      ok = await auth.register(_email.text.trim(), _password.text, _name.text.trim());
    }
    setState(() { _loading = false; });
    if (ok && mounted) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      setState(() { _error = 'Authentication failed. Please check credentials.'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(_isLogin ? 'Login' : 'Register', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 20),
              if (!_isLogin)
                TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name')),
              const SizedBox(height: 10),
              TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
              const SizedBox(height: 10),
              TextField(controller: _password, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
              const SizedBox(height: 20),
              if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 10),
              ElevatedButton(onPressed: _loading ? null : _submit, child: _loading ? const CircularProgressIndicator() : Text(_isLogin ? 'Login' : 'Register')),
              const SizedBox(height: 10),
              TextButton(onPressed: () { setState(() { _isLogin = !_isLogin; _error = null; }); }, child: Text(_isLogin ? "Don't have an account? Register" : "Already have an account? Login")),
            ],
          ),
        )
      )),
    );
  }
}