import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/operator_art.dart';
import '../core/session.dart';
import '../core/theme.dart';

class _AuthFrame extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget form;
  const _AuthFrame({required this.title, required this.subtitle, required this.form});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: AppBg(
          child: SafeArea(
            child: ListView(padding: const EdgeInsets.all(20), children: [
              Align(alignment: Alignment.centerLeft, child: IconButton(onPressed: () => Navigator.maybePop(context), icon: const Icon(Icons.arrow_back_rounded))),
              const Center(child: Operator(variant: 1, height: 130)),
              const SizedBox(height: 10),
              Disp(title, size: 44),
              const SizedBox(height: 6),
              Text(subtitle, style: const TextStyle(color: C.muted, fontSize: 15)),
              const SizedBox(height: 20),
              Glass(child: form),
            ]),
          ),
        ),
      );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final pass = TextEditingController();
  bool loading = false, hide = true;
  String error = '';

  Future<void> submit() async {
    setState(() { error = ''; loading = true; });
    try {
      final d = await Api.login(email.text.trim(), pass.text);
      final token = d['token']?.toString();
      if (token == null || token.isEmpty) throw ApiException('Authentication token was not received.');
      await Session.save(token, d['user'] is Map ? asMap(d['user']) : null);
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      setState(() => error = e is ApiException ? e.message : 'Login failed. Please check your credentials.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => _AuthFrame(
        title: 'Welcome back',
        subtitle: 'Log in to continue to your squad.',
        form: Column(children: [
          Banner2(error: error),
          TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: deco('Email', icon: Icons.mail_outline_rounded)),
          const SizedBox(height: 12),
          TextField(
            controller: pass,
            obscureText: hide,
            decoration: deco('Password', icon: Icons.lock_outline_rounded).copyWith(
              suffixIcon: IconButton(onPressed: () => setState(() => hide = !hide), icon: Icon(hide ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: C.faint)),
            ),
          ),
          const SizedBox(height: 18),
          GradButton('Login', loading: loading, onPressed: submit),
          const SizedBox(height: 10),
          TextButton(onPressed: () => Navigator.pushReplacementNamed(context, '/register'), child: const Text('New here? Create an account', style: TextStyle(color: C.pinkSoft))),
        ]),
      );
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final username = TextEditingController();
  final email = TextEditingController();
  final pass = TextEditingController();
  final confirm = TextEditingController();
  bool loading = false, hide = true;
  String error = '';

  Future<void> submit() async {
    if (pass.text != confirm.text) return setState(() => error = 'Passwords do not match.');
    if (pass.text.length < 8) return setState(() => error = 'Password must be at least 8 characters.');
    setState(() { error = ''; loading = true; });
    try {
      await Api.register(username.text.trim(), email.text.trim(), pass.text);
      if (!mounted) return;
      toast(context, 'Account created. Please log in.');
      Navigator.pushReplacementNamed(context, '/login');
    } catch (e) {
      setState(() => error = e is ApiException ? e.message : 'Registration failed. Please try again.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => _AuthFrame(
        title: 'Create account',
        subtitle: 'Join SquadUp and find your squad.',
        form: Column(children: [
          Banner2(error: error),
          TextField(controller: username, decoration: deco('Username', hint: 'letters, numbers, underscore', icon: Icons.person_outline_rounded)),
          const SizedBox(height: 12),
          TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: deco('Email', icon: Icons.mail_outline_rounded)),
          const SizedBox(height: 12),
          TextField(controller: pass, obscureText: hide, decoration: deco('Password (min 8)', icon: Icons.lock_outline_rounded)),
          const SizedBox(height: 12),
          TextField(
            controller: confirm,
            obscureText: hide,
            decoration: deco('Confirm password', icon: Icons.lock_outline_rounded).copyWith(
              suffixIcon: IconButton(onPressed: () => setState(() => hide = !hide), icon: Icon(hide ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: C.faint)),
            ),
          ),
          const SizedBox(height: 18),
          GradButton('Create account', loading: loading, onPressed: submit),
          const SizedBox(height: 10),
          TextButton(onPressed: () => Navigator.pushReplacementNamed(context, '/login'), child: const Text('Already have an account? Login', style: TextStyle(color: C.pinkSoft))),
        ]),
      );
}