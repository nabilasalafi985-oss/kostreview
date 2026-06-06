import 'package:flutter/material.dart';

class AuthColors {
  static const primary = Color(0xFF2563EB);
  static const secondary = Color(0xFF0F766E);
  static const background = Color(0xFFF6F8FB);
  static const surface = Color(0xFFFFFFFF);
  static const field = Color(0xFFFBFCFE);
  static const text = Color(0xFF0F172A);
  static const muted = Color(0xFF64748B);
  static const border = Color(0xFFE2E8F0);
  static const error = Color(0xFFDC2626);
}

InputDecoration authInputDecoration({
  required String label,
  required String hint,
  required IconData icon,
}) {
  const radius = BorderRadius.all(Radius.circular(8));

  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: Icon(icon),
    filled: true,
    fillColor: AuthColors.field,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    enabledBorder: const OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: AuthColors.border),
    ),
    focusedBorder: const OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: AuthColors.primary, width: 1.4),
    ),
    errorBorder: const OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: AuthColors.error),
    ),
    focusedErrorBorder: const OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: AuthColors.error, width: 1.4),
    ),
  );
}

class AuthPageShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const AuthPageShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          final horizontalPadding = isWide ? 32.0 : 20.0;
          final verticalPadding = isWide ? 32.0 : 20.0;

          return Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFFEFF6FF),
                        const Color(0xFFE0F2FE),
                        AuthColors.background,
                        const Color(0xFFF8FAFC),
                      ],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: verticalPadding,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: isWide ? 920 : 430),
                      child: isWide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const Expanded(child: _AuthIntro()),
                                const SizedBox(width: 32),
                                SizedBox(
                                  width: 430,
                                  child: _AuthPanel(
                                    title: title,
                                    subtitle: subtitle,
                                    child: child,
                                  ),
                                ),
                              ],
                            )
                          : _AuthPanel(
                              title: title,
                              subtitle: subtitle,
                              child: child,
                            ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AuthIntro extends StatelessWidget {
  const _AuthIntro();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _BrandRow(size: 52),
        SizedBox(height: 34),
        Text(
          'Temukan kost yang cocok dengan kebutuhanmu.',
          style: TextStyle(
            color: AuthColors.text,
            fontSize: 34,
            height: 1.16,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 14),
        Text(
          'KostReview membantu mahasiswa mencari kost, menyimpan favorite, dan membaca review dengan lebih nyaman.',
          style: TextStyle(color: AuthColors.muted, fontSize: 15, height: 1.55),
        ),
      ],
    );
  }
}

class _AuthPanel extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _AuthPanel({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AuthColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AuthColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A0F172A),
            blurRadius: 30,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (Navigator.canPop(context)) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.arrow_back),
                tooltip: 'Kembali',
              ),
            ),
            const SizedBox(height: 6),
          ],
          const _BrandRow(size: 44),
          const SizedBox(height: 30),
          Text(
            title,
            style: const TextStyle(
              color: AuthColors.text,
              fontSize: 26,
              height: 1.15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(
              color: AuthColors.muted,
              fontSize: 14,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 28),
          child,
        ],
      ),
    );
  }
}

class _BrandRow extends StatelessWidget {
  final double size;

  const _BrandRow({required this.size});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AuthColors.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.home_work_outlined,
            color: Colors.white,
            size: size * 0.55,
          ),
        ),
        const SizedBox(width: 12),
        const Flexible(
          child: Text(
            'KostReview',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AuthColors.text,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class AuthRoleSelector extends StatelessWidget {
  final String label;
  final String selectedRole;
  final bool isLoading;
  final ValueChanged<String> onChanged;

  const AuthRoleSelector({
    super.key,
    required this.label,
    required this.selectedRole,
    required this.isLoading,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF475569),
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<String>(
            showSelectedIcon: false,
            selected: {selectedRole},
            onSelectionChanged: isLoading
                ? null
                : (roles) {
                    onChanged(roles.first);
                  },
            style: SegmentedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF475569),
              selectedBackgroundColor: const Color(0xFFEFF6FF),
              selectedForegroundColor: AuthColors.primary,
              side: const BorderSide(color: AuthColors.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            segments: const [
              ButtonSegment<String>(
                value: 'mahasiswa',
                label: Text('Mahasiswa'),
                icon: Icon(Icons.school_outlined),
              ),
              ButtonSegment<String>(
                value: 'pemilik',
                label: Text('Pemilik'),
                icon: Icon(Icons.manage_accounts_outlined),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AuthPrimaryButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback onPressed;

  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: FilledButton(
        onPressed: isLoading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AuthColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
    );
  }
}
