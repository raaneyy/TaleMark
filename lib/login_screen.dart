import 'package:material_ui/material_ui.dart';
import 'package:tale_mark/home.dart';
import 'l10n/app_strings.dart';
import 'register_screen.dart';
import 'app_theme.dart';
import 'services/auth_services.dart';
import 'widgets/auth_widgets.dart';
import 'widgets/forgot_password_dialog.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscure = true;
  bool _isLoading = false;
  bool _isGoogleLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_isLoading) return;
    if (!formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      final result = await AuthService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      final userName = result['user']?['name'] ?? AppStrings.t('Pembaca', 'Reader');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.t(
              'Selamat datang kembali, $userName!',
              'Welcome back, $userName!',
            ),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } catch (e) {
      if (!mounted) return;

      String message = e.toString().replaceFirst('Exception: ', '');
      if (message.contains('Api10') || message.contains('ApiException: 10')) {
        message =
            'Google Sign-In ditolak (Error 10). Tunggu 3 hingga 5 menit hingga Google Cloud tersinkron atau restart aplikasi/HP.';
      } else if (message.contains('12500')) {
        message =
            'Periksa OAuth Consent Screen atau tambahkan email Anda ke Test Users di Google Cloud Console.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red.shade800,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Fungsi untuk menangani login Google
  Future<void> _handleGoogleLogin() async {
    if (_isLoading || _isGoogleLoading) return;

    FocusScope.of(context).unfocus();
    setState(() => _isGoogleLoading = true);

    try {
      final result = await AuthService.loginWithGoogle();

      if (!mounted) return;

      final userName = result['user']?['name'] ?? AppStrings.t('Pembaca', 'Reader');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.t('Selamat datang, $userName!', 'Welcome, $userName!'),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } catch (e) {
      if (!mounted) return;

      String message = e.toString().replaceFirst('Exception: ', '');
      if (message.contains('Api10') || message.contains('ApiException: 10')) {
        message =
            'Google Sign-In ditolak (Error 10). Tunggu 3 hingga 5 menit hingga Google Cloud tersinkron atau restart aplikasi/HP.';
      } else if (message.contains('12500')) {
        message =
            'Periksa OAuth Consent Screen atau tambahkan email Anda ke Test Users di Google Cloud Console.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red.shade800,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isGoogleLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.of(context);
    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: 40),
                Text(
                  AppStrings.tr(context, 'Masuk', 'Log In'),
                  style: AppTheme.serif(size: 34, color: p.ink),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.tr(
                    context,
                    'Lanjutkan ritme membaca yang tenang.',
                    'Continue your calm reading rhythm.',
                  ),
                  style: TextStyle(fontSize: 14, color: p.muted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                FieldLabel(AppStrings.tr(context, 'EMAIL', 'EMAIL'), small: true),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: TextStyle(color: p.ink),
                  decoration: InputDecoration(
                    hintText: AppStrings.tr(
                      context,
                      'nama@pustaka.com',
                      'name@library.com',
                    ),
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
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    FieldLabel(
                      AppStrings.tr(context, 'KATA SANDI', 'PASSWORD'),
                      small: true,
                    ),
                    GestureDetector(
                      onTap: () => showForgotPasswordDialog(context),
                      child: Text(
                        AppStrings.tr(context, 'Lupa?', 'Forgot?'),
                        style: TextStyle(fontSize: 12, color: p.muted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscure,
                  style: TextStyle(color: p.ink),
                  decoration: InputDecoration(
                    hintText: '••••••••',
                    hintStyle: TextStyle(color: p.muted),
                    fillColor: p.inset,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: p.muted,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (String? value) {
                    if (value == null || value.isEmpty) {
                      return AppStrings.t(
                        'Kata sandi tidak boleh kosong',
                        'Password cannot be empty',
                      );
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: p.surfaceStrong,
                    foregroundColor: p.onPrimary,
                  ),
                  onPressed: _isLoading ? null : _handleLogin,
                  child: _isLoading
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: p.onPrimary,
                          ),
                        )
                      : Text(AppStrings.tr(context, 'Masuk', 'Log In')),
                ),
                const SizedBox(height: 24),

                OrDivider(AppStrings.tr(context, 'ATAU', 'OR')),
                const SizedBox(height: 24),

                // Tombol Google sudah dihubungkan ke _handleGoogleLogin
                GoogleButton(
                  onPressed: _handleGoogleLogin,
                  isLoading: _isGoogleLoading,
                ),
                const SizedBox(height: 40),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppStrings.tr(
                        context,
                        'Belum punya akun?',
                        'Don\'t have an account?',
                      ),
                      style: TextStyle(fontSize: 13, color: p.muted),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RegisterScreen(),
                          ),
                        );
                      },
                      child: Text(
                        AppStrings.tr(context, 'Buat akun', 'Create account'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: p.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}