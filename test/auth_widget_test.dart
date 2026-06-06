import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tubes_kostreview/app.dart';
import 'package:tubes_kostreview/providers/auth_provider.dart';
import 'package:tubes_kostreview/screens/auth/login_screen.dart';
import 'package:tubes_kostreview/screens/auth/register_screen.dart';

Widget _withAuthProvider(Widget child) {
  return ChangeNotifierProvider<AuthProvider>(
    create: (_) => AuthProvider(),
    child: MaterialApp(home: child),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('app opens the login screen', (tester) async {
    await tester.pumpWidget(const KostReviewApp());
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke akun'), findsOneWidget);
    expect(find.text('Masuk sebagai'), findsOneWidget);
    expect(find.text('Mahasiswa'), findsOneWidget);
    expect(find.text('Pemilik'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('login form shows required validation messages', (tester) async {
    await tester.pumpWidget(_withAuthProvider(const LoginScreen()));

    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pump();

    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Password wajib diisi'), findsOneWidget);
  });

  testWidgets('register form shows required validation messages', (
    tester,
  ) async {
    await tester.pumpWidget(
      _withAuthProvider(const RegisterScreen(initialRole: 'pemilik')),
    );

    final registerButton = find.widgetWithText(FilledButton, 'Daftar');

    await tester.ensureVisible(registerButton);
    await tester.tap(registerButton);
    await tester.pump();

    expect(find.text('Nama wajib diisi'), findsOneWidget);
    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Password wajib diisi'), findsOneWidget);
  });
}
