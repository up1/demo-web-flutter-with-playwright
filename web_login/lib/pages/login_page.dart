import 'package:flutter/material.dart';

import '../auth/auth_api.dart';
import '../auth/validators.dart';

/// Every interactive/visible element is wrapped in Semantics with a stable
/// `identifier` (rendered as `flt-semantics-identifier` on web) plus a label,
/// so Playwright can use getByTestId / getByRole.
class LoginPage extends StatefulWidget {
  final AuthApi api;
  const LoginPage({super.key, required this.api});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  LoginResult? _result;

  Future<void> _submit() async {
    setState(() => _result = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final r = await widget.api.login(_username.text.trim(), _password.text);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _result = r;
    });
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    identifier: 'login-title',
                    header: true,
                    child: const Text('Login',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 28, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 24),
                  Semantics(
                    identifier: 'username-input',
                    child: TextFormField(
                      controller: _username,
                      decoration: const InputDecoration(
                          labelText: 'Username',
                          border: OutlineInputBorder()),
                      validator: Validators.username,
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    identifier: 'password-input',
                    child: TextFormField(
                      controller: _password,
                      obscureText: _obscure,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        border: const OutlineInputBorder(),
                        suffixIcon: Semantics(
                          identifier: 'toggle-password',
                          label: _obscure ? 'Show password' : 'Hide password',
                          button: true,
                          excludeSemantics: true,
                          child: IconButton(
                            icon: Icon(_obscure
                                ? Icons.visibility
                                : Icons.visibility_off),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          ),
                        ),
                      ),
                      validator: Validators.password,
                      onFieldSubmitted: (_) => _submit(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Semantics(
                    identifier: 'login-button',
                    label: 'Login',
                    button: true,
                    excludeSemantics: true,
                    child: FilledButton(
                      onPressed: _loading ? null : _submit,
                      child: _loading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Login'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_result != null)
                    Semantics(
                      identifier: _result!.success
                          ? 'login-success'
                          : 'login-error',
                      liveRegion: true,
                      child: Text(
                        _result!.message,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: _result!.success
                                ? Colors.green
                                : Colors.red),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
