import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../home/home_screen.dart';
import 'auth_widgets.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  final String initialRole;

  const RegisterScreen({super.key, this.initialRole = 'mahasiswa'});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();

  late String selectedRole;
  bool isPasswordHidden = true;

  @override
  void initState() {
    super.initState();
    selectedRole = widget.initialRole;
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final isValid = formKey.currentState?.validate() ?? false;

    if (!isValid) return;

    FocusScope.of(context).unfocus();

    final phone = phoneController.text.trim();
    final authProvider = context.read<AuthProvider>();

    final result = await authProvider.register(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      password: passwordController.text,
      role: selectedRole,
      phone: phone.isEmpty ? null : phone,
    );

    if (!mounted) return;

    if (result['success'] == true) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result['message'] ?? 'Register gagal')),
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
              label: 'Daftar sebagai',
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
              controller: nameController,
              enabled: !isLoading,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              decoration: authInputDecoration(
                label: 'Nama lengkap',
                hint: 'Nama kamu',
                icon: Icons.person_outline,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama wajib diisi';
                }

                return null;
              },
            ),
            const SizedBox(height: 16),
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
              controller: phoneController,
              enabled: !isLoading,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.telephoneNumber],
              decoration: authInputDecoration(
                label: 'Nomor HP',
                hint: 'Opsional',
                icon: Icons.phone_outlined,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: passwordController,
              enabled: !isLoading,
              obscureText: isPasswordHidden,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              onFieldSubmitted: (_) => isLoading ? null : _register(),
              decoration:
                  authInputDecoration(
                    label: 'Password',
                    hint: 'Minimal 6 karakter',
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

                if (value.length < 6) {
                  return 'Password minimal 6 karakter';
                }

                return null;
              },
            ),
            const SizedBox(height: 24),
            AuthPrimaryButton(
              label: 'Daftar',
              isLoading: isLoading,
              onPressed: _register,
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Sudah punya akun?',
                  style: TextStyle(color: AuthColors.muted),
                ),
                TextButton(
                  onPressed: isLoading
                      ? null
                      : () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  LoginScreen(expectedRole: selectedRole),
                            ),
                            (route) => false,
                          );
                        },
                  child: const Text('Masuk'),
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
      title: 'Buat akun baru',
      subtitle: 'Lengkapi data akun untuk mulai menggunakan aplikasi.',
      child: _buildForm(isLoading),
    );
  }
}
