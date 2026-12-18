
import 'package:flutter/material.dart';

import '../contract/service_scope.dart';
import '../contract/services.dart';
import '../contract/keys.dart';
import '../variant.dart';
import 'doctors_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String? errorMessage;
  bool isLoading = false;
  bool _checkedLogin = false;

@override
void didChangeDependencies() {
  super.didChangeDependencies();

  if (!_checkedLogin) {
    _checkedLogin = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      checkLogin();
    });
  }
}

void checkLogin() {
  final auth = ServiceScope.of(context).auth;

  if (auth.currentEmail != null) {
    openDoctors();
  }
}

  void openDoctors() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const DoctorsScreen(),
      ),
    );
  }

  Future<void> authenticate(bool register) async {
    setState(() {
      errorMessage = null;
      isLoading = true;
    });

    final auth = ServiceScope.of(context).auth;

    try {
      if (register) {
        await auth.register(
          emailController.text.trim(),
          passwordController.text,
        );
      } else {
        await auth.signIn(
          emailController.text.trim(),
          passwordController.text,
        );
      }

      if (mounted) openDoctors();
    } on AuthFailure catch (e) {
      if (mounted) {
        setState(() => errorMessage = e.message);
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teal = Theme.of(context).colorScheme.primary;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.local_hospital, size: 60, color: teal),
                const SizedBox(height: 8),
                Text(
                  'MediBook',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: teal,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Student ID: ${Variant.studentId}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF757575),
                  ),
                ),
                const SizedBox(height: 32),

                const Text('Email', style: TextStyle(fontSize: 14)),
                const SizedBox(height: 8),
                TextField(
                  key: K.email,
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),
                const Text('Password', style: TextStyle(fontSize: 14)),
                const SizedBox(height: 8),
                TextField(
                  key: K.password,
                  controller: passwordController,
                  obscureText: true,
                  enableSuggestions: false,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 24),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    key: K.signIn,
                    onPressed: isLoading ? null : () => authenticate(false),
                    child: const Text('Sign in'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    key: K.register,
                    onPressed: isLoading ? null : () => authenticate(true),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: teal,
                      side: BorderSide(color: teal),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Create account'),
                  ),
                ),

                if (isLoading) ...[
                  const SizedBox(height: 12),
                  const Center(child: CircularProgressIndicator()),
                ],

                if (errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    errorMessage!,
                    key: K.loginError,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 14,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
