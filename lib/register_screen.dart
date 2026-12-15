import 'package:material_ui/material_ui.dart';
import 'home.dart';
import 'app_theme.dart';
import 'l10n/app_strings.dart';
import 'services/auth_services.dart';
import 'widgets/auth_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key}); // Konstruktor gaya baru

  @override
  State<RegisterScreen> createState() => _RegisterScreenState(); // Tipe createState baru
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Tambahan Controller (termasuk nameController)
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Variabel untuk visibilitas sandi & status loading
  bool _obscure = true;
  bool _hasMinLength = false;
  bool _isLoading = false;
  bool _isGoogleLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (_isLoading) return;
    if (!formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      final result = await AuthService.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      final userName = result['user']?['name'] ?? _nameController.text.trim();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.t(
              'Akun berhasil dibuat! Selamat datang, $userName.',
              'Account created! Welcome, $userName.',
            ),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
        (route) => false,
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
            AppStrings.t(
              'Akun Google terhubung! Selamat datang, $userName.',
              'Google account connected! Welcome, $userName.',
            ),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
        (route) => false,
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
          child: Container(
            padding: const EdgeInsets.all(32.0),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Image.asset(
                    'assets/images/logo_talemark.png',
                    height: 110,
                    color: p.isDark ? p.ink : null,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.tr(
                      context,
                      'Mulai pelacak bacaan Anda',
                      'Start your reading tracker',
                    ),
                    style: AppTheme.serif(size: 28, color: p.ink),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),

                  FieldLabel(
                    AppStrings.tr(
                      context,
                      'Nama Panggilan Pembaca',
                      'Reader Display Name',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameController,
                    style: TextStyle(color: p.ink),
                    decoration: InputDecoration(
                      hintText: AppStrings.tr(
                        context,
                        'Misal: Leila Chudori',
                        'e.g. Jane Austen',
                      ),
                      hintStyle: TextStyle(fontSize: 14, color: p.muted),
                      fillColor: p.inset,
                      prefixIcon: Icon(Icons.edit_note, color: p.muted),
                    ),
                    validator: (String? value) {
                      if (value == null || value.isEmpty) {
                        return AppStrings.t(
                          'Nama tidak boleh kosong',
                          'Name cannot be empty',
                        );
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  FieldLabel(
                    AppStrings.tr(context, 'Alamat Email', 'Email Address'),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: TextStyle(color: p.ink),
                    decoration: InputDecoration(
                      hintText: AppStrings.tr(
                        context,
                        'nama@domain.com',
                        'name@domain.com',
                      ),
                      hintStyle: TextStyle(fontSize: 14, color: p.muted),
                      fillColor: p.inset,
                      prefixIcon: Icon(Icons.alternate_email, color: p.muted),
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
                  const SizedBox(height: 16),

                  FieldLabel(AppStrings.tr(context, 'Kata Sandi', 'Password')),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscure,
                    style: TextStyle(color: p.ink),
                    onChanged: (value) =>
                        setState(() => _hasMinLength = value.length >= 8),
                    decoration: InputDecoration(
                      hintText: AppStrings.tr(
                        context,
                        'Minimal 8 karakter rahasia',
                        'Minimum 8 secret characters',
                      ),
                      hintStyle: TextStyle(fontSize: 14, color: p.muted),
                      fillColor: p.inset,
                      prefixIcon: Icon(Icons.lock_outline, color: p.muted),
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
                  const SizedBox(height: 20),

                  Text.rich(
                    TextSpan(
                      style: TextStyle(
                        fontSize: 12,
                        color: p.muted,
                        height: 1.5,
                      ),
                      children: [
                        TextSpan(
                          text: AppStrings.tr(
                            context,
                            'Dengan mendaftar, Anda menyetujui ',
                            'By signing up, you agree to ',
                          ),
                        ),
                        TextSpan(
                          text: AppStrings.tr(
                            context,
                            'Ketentuan Layanan',
                            'Terms of Service',
                          ),
                          style: TextStyle(
                            color: p.ink,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        const TextSpan(text: ' & '),
                        TextSpan(
                          text: AppStrings.tr(
                            context,
                            'Kebijakan Privasi',
                            'Privacy Policy',
                          ),
                          style: TextStyle(
                            color: p.ink,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        const TextSpan(text: ' TaleMark.'),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: p.surfaceStrong,
                      foregroundColor: p.onPrimary,
                    ),
                    onPressed: _isLoading ? null : _handleRegister,
                    child: _isLoading
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: p.onPrimary,
                            ),
                          )
                        : Text(
                            AppStrings.tr(
                              context,
                              'Buat Akun TaleMark →',
                              'Create TaleMark Account →',
                            ),
                          ),
                  ),
                  const SizedBox(height: 20),

                  OrDivider(
                    AppStrings.tr(
                      context,
                      'ATAU DAFTAR DENGAN',
                      'OR SIGN UP WITH',
                    ),
                  ),
                  const SizedBox(height: 20),

                  GoogleButton(
                    onPressed: _handleGoogleLogin,
                    isLoading: _isGoogleLoading,
                  ),
                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppStrings.tr(
                          context,
                          'Sudah memiliki akun? ',
                          'Already have an account? ',
                        ),
                        style: TextStyle(fontSize: 13, color: p.muted),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Text(
                          AppStrings.tr(context, 'Masuk›', 'Log in›'),
                          style: AppTheme.serif(size: 18, color: p.ink)
                              .copyWith(decoration: TextDecoration.underline),
                        ),
                      ),
                    ],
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