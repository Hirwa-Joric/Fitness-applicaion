import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth.dart';
import '../l10n/generated/app_localizations.dart';
// Simplified: manual login/signup instead of phone bridge
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _serverCtrl = TextEditingController(text: 'https://wger.de');
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  bool _busy = false;
  String? _error;
  bool _signup = false;

  @override
  void dispose() {
    _serverCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final auth = context.read<AuthProvider>();
    try {
      if (_signup) {
        await auth.registerAndLogin(
          serverUrl: _serverCtrl.text,
          username: _usernameCtrl.text,
          password: _passwordCtrl.text,
          email: _emailCtrl.text,
        );
      } else {
        await auth.loginWithPassword(
          serverUrl: _serverCtrl.text,
          username: _usernameCtrl.text,
          password: _passwordCtrl.text,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } catch (e) {
      setState(() => _error = e.toString());
    }
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final i18n = AppLocalizations.of(context)!;
    // Simplify layout to avoid complex constraints that can break
    // on small, round Wear OS screens. Keep it scrollable at all times.
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          primary: true,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(10),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        ChoiceChip(
                          label: Text(i18n.login),
                          selected: !_signup,
                          onSelected: (v) => setState(() => _signup = false),
                        ),
                        ChoiceChip(
                          label: Text(i18n.signUp),
                          selected: _signup,
                          onSelected: (v) => setState(() => _signup = true),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(i18n.appTitle, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    _LabeledField(
                      controller: _serverCtrl,
                      label: i18n.serverUrl,
                      keyboardType: TextInputType.url,
                      validator: (v) => (v == null || v.isEmpty) ? i18n.required : null,
                    ),
                    const SizedBox(height: 6),
                    _LabeledField(
                      controller: _usernameCtrl,
                      label: i18n.username,
                      validator: (v) => (v == null || v.isEmpty) ? i18n.required : null,
                      autofillHints: const [AutofillHints.username],
                    ),
                    const SizedBox(height: 6),
                    _LabeledField(
                      controller: _passwordCtrl,
                      label: i18n.password,
                      obscureText: true,
                      validator: (v) => (v == null || v.length < 4) ? i18n.tooShort : null,
                      autofillHints: const [AutofillHints.password],
                    ),
                    if (_signup) ...[
                      const SizedBox(height: 6),
                          _LabeledField(
                            controller: _emailCtrl,
                            label: i18n.emailOptional,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                          ),
                    ],
                    const SizedBox(height: 10),
                    if (_error != null)
                      Text(_error!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
                    const SizedBox(height: 6),
                    _busy
                        ? const Center(child: CircularProgressIndicator())
                        : FilledButton(
                            onPressed: _onSubmit,
                            child: Text(_signup ? i18n.createAccount : i18n.login),
                          ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final bool obscureText;
  final List<String>? autofillHints;

  const _LabeledField({
    required this.controller,
    required this.label,
    this.validator,
    this.keyboardType,
    this.obscureText = false,
    this.autofillHints,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      autofillHints: autofillHints,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        border: const OutlineInputBorder(),
      ),
      validator: validator,
    );
  }
}
