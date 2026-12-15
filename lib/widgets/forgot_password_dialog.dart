import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import '../app_theme.dart';
import '../l10n/app_strings.dart';
import 'auth_widgets.dart';

Future<void> showForgotPasswordDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black26,
    builder: (_) => BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
      child: const _ForgotPasswordDialog(),
    ),
  );
}

class _ForgotPasswordDialog extends StatefulWidget {
  const _ForgotPasswordDialog();

  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmController = TextEditingController();

  int _step = 0; // 0 = email, 1 = kode, 2 = kata sandi baru
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _hasMinLength = false;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _newPasswordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _back() {
    if (_step == 0) {
      Navigator.pop(context);
    } else {
      setState(() => _step--);
    }
  }

  void _next() {
    if (!_formKey.currentState!.validate()) return;

    if (_step == 0) {
      // TODO: kirim kode verifikasi ke _emailController.text
      setState(() => _step = 1);
    } else if (_step == 1) {
      // TODO: verifikasi kode dari _codeController.text
      setState(() => _step = 2);
    } else {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.t(
              'Kata sandi berhasil diubah',
              'Password changed successfully',
            ),
          ),
        ),
      );
    }
  }

  Widget _label(String text, Color ink) =>
      Text(text, style: TextStyle(fontSize: 11, color: ink));

  List<Widget> _buildStep(AppPalette p) {
    switch (_step) {
      case 0:
        return [
          _label(
            AppStrings.tr(
              context,
              'Masukkan email akun Anda',
              'Input your account email',
            ),
            p.ink,
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const ValueKey('email'),
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            style: TextStyle(color: p.ink),
            decoration: InputDecoration(
              hintText: AppStrings.tr(context, 'Email Anda', 'Your Email'),
              hintStyle: TextStyle(color: p.muted),
              fillColor: p.inset,
            ),
            validator: (String? value) {
              if (value == null || value.isEmpty) {
                return AppStrings.t(
                  'Email tidak boleh kosong',
                  'Email cannot be empty',
                );
              }
              if (!value.contains('@')) {
                return AppStrings.t(
                  'Format email tidak valid',
                  'Invalid email format',
                );
              }
              return null;
            },
          ),
        ];
      case 1:
        return [
          _label(
            AppStrings.tr(context, 'Masukkan kode', 'Enter code'),
            p.ink,
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const ValueKey('code'),
            controller: _codeController,
            keyboardType: TextInputType.number,
            style: TextStyle(color: p.ink),
            decoration: InputDecoration(
              hintText: AppStrings.tr(context, 'Kode', 'Code'),
              hintStyle: TextStyle(color: p.muted),
              fillColor: p.inset,
            ),
            validator: (String? value) {
              if (value == null || value.isEmpty) {
                return AppStrings.t(
                  'Kode tidak boleh kosong',
                  'Code cannot be empty',
                );
              }
              return null;
            },
          ),
        ];
      default:
        return [
          TextFormField(
            key: const ValueKey('new'),
            controller: _newPasswordController,
            obscureText: _obscureNew,
            style: TextStyle(color: p.ink),
            onChanged: (value) =>
                setState(() => _hasMinLength = value.length >= 8),
            decoration: InputDecoration(
              hintText: AppStrings.tr(
                context,
                'Kata Sandi Baru',
                'New Password',
              ),
              hintStyle: TextStyle(color: p.muted),
              fillColor: p.inset,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureNew
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: p.muted,
                ),
                onPressed: () => setState(() => _obscureNew = !_obscureNew),
              ),
            ),
            validator: (String? value) {
              if (value == null || value.isEmpty) {
                return AppStrings.t(
                  'Kata sandi tidak boleh kosong',
                  'Password cannot be empty',
                );
              }
              if (value.length < 8) {
                return AppStrings.t(
                  'Minimal 8 karakter',
                  'Minimum 8 characters',
                );
              }
              return null;
            },
          ),
          const SizedBox(height: 8),
          PasswordRequirement(met: _hasMinLength),
          const SizedBox(height: 16),
          TextFormField(
            key: const ValueKey('confirm'),
            controller: _confirmController,
            obscureText: _obscureConfirm,
            style: TextStyle(color: p.ink),
            decoration: InputDecoration(
              hintText: AppStrings.tr(
                context,
                'Ketik Ulang Kata Sandi Baru',
                'Re-type New Password',
              ),
              hintStyle: TextStyle(color: p.muted),
              fillColor: p.inset,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: p.muted,
                ),
                onPressed: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
              ),
            ),
            validator: (String? value) {
              if (value == null || value.isEmpty) {
                return AppStrings.t(
                  'Ketik ulang kata sandi',
                  'Re-enter your password',
                );
              }
              if (value != _newPasswordController.text) {
                return AppStrings.t(
                  'Kata sandi tidak sama',
                  'Passwords do not match',
                );
              }
              return null;
            },
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.of(context);
    return Dialog(
      backgroundColor: p.card,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: _back,
                  icon: Icon(Icons.arrow_back, size: 20, color: p.ink),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                AppStrings.tr(context, 'Lupa Kata Sandi?', 'Forgot Password?'),
                style: AppTheme.serif(size: 26, color: p.ink),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ..._buildStep(p),
              const SizedBox(height: 24),
              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: p.surfaceStrong,
                    foregroundColor: p.onPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 14,
                    ),
                  ),
                  onPressed: _next,
                  child: Text(
                    _step == 2
                        ? AppStrings.tr(
                            context,
                            'Ubah Kata Sandi',
                            'Change Password',
                          )
                        : AppStrings.tr(context, 'Kirim Kode', 'Send Code'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
