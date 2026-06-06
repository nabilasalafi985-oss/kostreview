import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../home/home_screen.dart';
import 'auth_widgets.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  final String expectedRole;

  const LoginScreen({super.key, this.expectedRole = 'mahasiswa'});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  late String selectedRole;
  bool isPasswordHidden = true;

  @override
  void initState() {
    super.initState();
    selectedRole = widget.expectedRole;
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  String get wrongRoleMessage {
    if (selectedRole == 'pemilik') {
      return 'Akun ini bukan akun pemilik kost';
    }

    return 'Akun ini bukan akun mahasiswa';
  }

  Future<void> _finishLogin() async {
    final loggedUser = context.read<AuthProvider>().user;

    if (loggedUser?.role != selectedRole) {
      await context.read<AuthProvider>().logout();

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(wrongRoleMessage)));
      return;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  Future<void> _login() async {
    final isValid = formKey.currentState?.validate() ?? false;

    if (!isValid) return;

    FocusScope.of(context).unfocus();

    final authProvider = context.read<AuthProvider>();

    final result = await authProvider.login(
      email: emailController.text.trim(),
      password: passwordController.text,
    );

    if (!mounted) return;

    if (result['success'] == true) {
      await _finishLogin();
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(result['message'] ?? 'Login gagal')));
  }

  Future<void> _loginWithGoogle() async {
    FocusScope.of(context).unfocus();

    final result = await context.read<AuthProvider>().loginWithGoogle(
      role: selectedRole,
    );

    if (!mounted) return;

    if (result['success'] == true) {
      await _finishLogin();
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result['message'] ?? 'Login Google gagal')),
    );
  }

  Widget _buildForm(bool isLoading) {
    return Form(
      key: formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthRoleSelector(
              label: 'Masuk sebagai',
              selectedRole: selectedRole,
              isLoading: isLoading,
              onChanged: (role) {
                setState(() {
                  selectedRole = role;
                });
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: emailController,
              enabled: !isLoading,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              decoration: authInputDecoration(
                label: 'Email',
                hint: 'nama@email.com',
                icon: Icons.email_outlined,
              ),
              validator: (value) {
                final email = value?.trim() ?? '';

                if (email.isEmpty) {
                  return 'Email wajib diisi';
                }

                if (!email.contains('@')) {
                  return 'Format email belum benar';
                }

                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: passwordController,
              enabled: !isLoading,
              obscureText: isPasswordHidden,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onFieldSubmitted: (_) => isLoading ? null : _login(),
              decoration:
                  authInputDecoration(
                    label: 'Password',
                    hint: 'Masukkan password',
                    icon: Icons.lock_outline,
                  ).copyWith(
                    suffixIcon: IconButton(
                      onPressed: isLoading
                          ? null
                          : () {
                              setState(() {
                                isPasswordHidden = !isPasswordHidden;
                              });
                            },
                      icon: Icon(
                        isPasswordHidden
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      tooltip: isPasswordHidden
                          ? 'Tampilkan password'
                          : 'Sembunyikan password',
                    ),
                  ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Password wajib diisi';
                }

                return null;
              },
            ),
            const SizedBox(height: 24),
            AuthPrimaryButton(
              label: 'Masuk',
              isLoading: isLoading,
              onPressed: _login,
            ),
            const SizedBox(height: 16),
            Row(
              children: const [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'atau',
                    style: TextStyle(color: AuthColors.muted, fontSize: 12),
                  ),
                ),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: isLoading ? null : _loginWithGoogle,
                icon: const Icon(Icons.g_mobiledata, size: 30),
                label: const Text(
                  'Masuk dengan Google',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Belum punya akun?',
                  style: TextStyle(color: AuthColors.muted),
                ),
                TextButton(
                  onPressed: isLoading
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  RegisterScreen(initialRole: selectedRole),
                            ),
                          );
                        },
                  child: const Text('Daftar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return AuthPageShell(
      title: 'Masuk ke akun',
      subtitle: 'Gunakan email dan password yang sudah terdaftar.',
      child: _buildForm(isLoading),
    );
  }
}
