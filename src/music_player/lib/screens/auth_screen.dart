// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_constants.dart';
import '../services/auth_service.dart';
import '../state/session_state.dart';
import '../theme/app_theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  AuthMode _mode = AuthMode.login;
  String? _activationUrl;
  String? _message;

  void _showRegister(String? activationUrl, String message) {
    setState(() {
      _activationUrl = activationUrl;
      _message = message;
      _mode = AuthMode.login;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.background,
              AppTheme.surfaceWarm,
              AppTheme.background,
            ],
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _BrandHeader(),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppTheme.border, width: 1.5),
                      borderRadius: BorderRadius.circular(8),
                      color: AppTheme.surface,
                      boxShadow: const [
                        BoxShadow(
                          color: AppTheme.shadow,
                          blurRadius: 32,
                          offset: Offset(0, 18),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          _mode == AuthMode.register
                              ? 'Create your account'
                              : _mode == AuthMode.reset
                                  ? 'Reset password'
                                  : 'Log in to continue',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _mode == AuthMode.register
                              ? 'New profile.'
                              : _mode == AuthMode.reset
                                  ? 'Password help.'
                                  : 'Welcome back.',
                          style: const TextStyle(color: AppTheme.textSecondary),
                        ),
                        const SizedBox(height: 24),
                        if (_message != null) ...[
                          _Notice(
                            text: _message!,
                            actionLabel:
                                _activationUrl == null ? null : 'Activate now',
                            onAction: _activationUrl == null
                                ? null
                                : () async {
                                    final result = await AuthService.activate(
                                        _activationUrl!);
                                    if (!context.mounted) return;
                                    setState(() {
                                      _message = result.message;
                                      _activationUrl = null;
                                    });
                                  },
                          ),
                          const SizedBox(height: 18),
                        ],
                        if (_mode == AuthMode.login)
                          _LoginForm(
                            onRegister: () =>
                                setState(() => _mode = AuthMode.register),
                            onForgot: () =>
                                setState(() => _mode = AuthMode.reset),
                          )
                        else if (_mode == AuthMode.register)
                          _RegisterForm(
                            onComplete: _showRegister,
                            onLogin: () =>
                                setState(() => _mode = AuthMode.login),
                          )
                        else
                          _ResetForm(
                              onBack: () =>
                                  setState(() => _mode = AuthMode.login)),
                      ],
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

enum AuthMode { login, register, reset }

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppTheme.accent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: AppTheme.shadow,
                blurRadius: 24,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: const Text(
            '67',
            style: TextStyle(
              color: Color(0xFF1A1110),
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Text(
            AppConstants.appName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm({
    required this.onRegister,
    required this.onForgot,
  });

  final VoidCallback onRegister;
  final VoidCallback onForgot;

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final user = await AuthService.login(_username.text, _password.text);
      if (!mounted) return;
      context.read<SessionState>().signIn(user);
    } catch (error) {
      _username.clear();
      _password.clear();
      setState(() => _error = _cleanError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) _ErrorText(_error!),
        _Input(controller: _username, label: 'Username', maxLength: 50),
        const SizedBox(height: 12),
        _PasswordInput(controller: _password, label: 'Password'),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: _loading ? null : _submit,
          child: Text(_loading ? 'Logging in...' : 'Log In'),
        ),
        TextButton(
            onPressed: widget.onForgot, child: const Text('Forgot Password')),
        TextButton(
            onPressed: widget.onRegister, child: const Text('Create account')),
      ],
    );
  }
}

class _RegisterForm extends StatefulWidget {
  const _RegisterForm({
    required this.onComplete,
    required this.onLogin,
  });

  final void Function(String? activationUrl, String message) onComplete;
  final VoidCallback onLogin;

  @override
  State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<_RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _surname = TextEditingController();
  final _email = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _repeatPassword = TextEditingController();
  String? _role;
  bool _loading = false;
  bool _submitted = false;
  String? _error;

  bool get _canRegister => _role != null && !_loading;

  @override
  void dispose() {
    _firstName.dispose();
    _surname.dispose();
    _email.dispose();
    _username.dispose();
    _password.dispose();
    _repeatPassword.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitted = true;
      _error = null;
    });
    if (!_formKey.currentState!.validate() || _role == null) return;
    setState(() => _loading = true);
    try {
      final result = await AuthService.register(
        firstName: _firstName.text.trim(),
        surname: _surname.text.trim(),
        email: _email.text.trim(),
        username: _username.text.trim(),
        password: _password.text,
        role: _role!,
      );
      widget.onComplete(result.activationUrl, result.message);
    } catch (error) {
      setState(() => _error = _cleanError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) _ErrorText(_error!),
          _Input(
              controller: _firstName,
              label: 'First Name',
              validator: _nameValidator),
          const SizedBox(height: 12),
          _Input(
              controller: _surname,
              label: 'Surname',
              validator: _nameValidator),
          const SizedBox(height: 12),
          _Input(
              controller: _email, label: 'Email', validator: _emailValidator),
          const SizedBox(height: 12),
          _Input(
            controller: _username,
            label: 'Username',
            maxLength: 50,
            validator: _metadataValidator,
          ),
          const SizedBox(height: 12),
          _PasswordInput(
              controller: _password,
              label: 'Password',
              validator: _passwordValidator),
          const SizedBox(height: 12),
          _PasswordInput(
            controller: _repeatPassword,
            label: 'Repeat Password',
            validator: (value) {
              if (_empty(value)) return 'Field cannot be empty';
              if (value != _password.text) {
                return 'The provided passwords do not match';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: RadioListTile<String>(
                  title: const Text('Artist'),
                  value: 'artist',
                  groupValue: _role,
                  onChanged: (value) => setState(() => _role = value),
                ),
              ),
              Expanded(
                child: RadioListTile<String>(
                  title: const Text('Listener'),
                  value: 'listener',
                  groupValue: _role,
                  onChanged: (value) => setState(() => _role = value),
                ),
              ),
            ],
          ),
          if (_submitted && _role == null)
            const _ErrorText('Field cannot be empty'),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _canRegister ? _submit : null,
            child: Text(_loading ? 'Registering...' : 'Register'),
          ),
          TextButton(onPressed: widget.onLogin, child: const Text('Log In')),
        ],
      ),
    );
  }
}

class _ResetForm extends StatefulWidget {
  const _ResetForm({required this.onBack});

  final VoidCallback onBack;

  @override
  State<_ResetForm> createState() => _ResetFormState();
}

class _ResetFormState extends State<_ResetForm> {
  final _email = TextEditingController();
  String? _message;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    final result = await AuthService.requestPasswordReset(_email.text);
    setState(() {
      _message = result.message;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_message != null) _Notice(text: _message!),
        _Input(controller: _email, label: 'Email'),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: _loading ? null : _submit,
          child: Text(_loading ? 'Sending...' : 'Send reset link'),
        ),
        TextButton(
            onPressed: widget.onBack, child: const Text('Back to Log In')),
      ],
    );
  }
}

class _Input extends StatelessWidget {
  const _Input({
    required this.controller,
    required this.label,
    this.validator,
    this.maxLength,
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLength: maxLength,
      validator: validator ??
          (value) => _empty(value) ? 'Field cannot be empty' : null,
      decoration: InputDecoration(labelText: label, counterText: ''),
    );
  }
}

class _PasswordInput extends StatefulWidget {
  const _PasswordInput({
    required this.controller,
    required this.label,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;

  @override
  State<_PasswordInput> createState() => _PasswordInputState();
}

class _PasswordInputState extends State<_PasswordInput> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _obscure,
      validator: widget.validator ??
          (value) => _empty(value) ? 'Field cannot be empty' : null,
      decoration: InputDecoration(
        labelText: widget.label,
        suffixIcon: IconButton(
          tooltip: _obscure ? 'Show password' : 'Hide password',
          icon: Icon(_obscure
              ? Icons.visibility_rounded
              : Icons.visibility_off_rounded),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, this.actionLabel, this.onAction});

  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: AppTheme.border),
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text),
          if (actionLabel != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: onAction, child: Text(actionLabel!)),
            ),
          ],
        ],
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(text, style: const TextStyle(color: AppTheme.danger)),
    );
  }
}

bool _empty(String? value) => value == null || value.trim().isEmpty;

String? _nameValidator(String? value) {
  if (_empty(value)) return 'Field cannot be empty';
  if (!RegExp(r'^[A-Za-z -]+$').hasMatch(value!.trim())) {
    return 'Invalid characters in name';
  }
  return null;
}

String? _emailValidator(String? value) {
  if (_empty(value)) return 'Field cannot be empty';
  if (!value!.trim().toLowerCase().endsWith('@gmail.com')) {
    return 'Email must end in @gmail.com';
  }
  return null;
}

String? _metadataValidator(String? value) {
  if (_empty(value)) return 'Field cannot be empty';
  if (RegExp(r'[<>]').hasMatch(value!)) return 'Invalid input detected';
  return null;
}

String? _passwordValidator(String? value) {
  if (_empty(value)) return 'Field cannot be empty';
  final password = value!;
  final valid = password.length >= 8 &&
      RegExp(r'[A-Za-z]').hasMatch(password) &&
      RegExp(r'\d').hasMatch(password) &&
      RegExp(r'[!?#$%^&*@\-+=]').hasMatch(password);
  return valid
      ? null
      : 'Password must include 8 chars, a letter, digit, and special character';
}

String _cleanError(Object error) {
  return error.toString().replaceFirst('Exception: ', '');
}
