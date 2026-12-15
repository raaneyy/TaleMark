import 'package:material_ui/material_ui.dart';
import '../app_theme.dart';
<<<<<<< HEAD

=======
import '../l10n/app_strings.dart';
>>>>>>> front-end_calvin

/// Label di atas field. small = true untuk gaya "EMAIL" (kapital kecil).
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.small = false});
  final String text;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.of(context);
    return Text(
      text,
      style: small
          ? TextStyle(
              fontSize: 11,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w500,
              color: p.muted,
            )
          : TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: p.ink,
            ),
    );
  }
}

/// Garis - teks - garis, contoh: "ATAU"
class OrDivider extends StatelessWidget {
  const OrDivider(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.of(context);
    final line = Expanded(child: Divider(color: p.divider, thickness: 1));
    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 0.8,
              color: p.muted,
            ),
          ),
        ),
        line,
      ],
    );
  }
}

/// Tombol Google abu muda dengan logo
class GoogleButton extends StatelessWidget {
  const GoogleButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });
  final VoidCallback onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.of(context);
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: p.inset,
        foregroundColor: p.ink,
      ),
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: p.ink,
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/images/google_logo.png', height: 18),
                const SizedBox(width: 8),
                const Text('Google'),
              ],
            ),
    );
  }
}

/// Indikator "Min. 8 karakter" (berubah jadi centang hijau saat terpenuhi)
/// dan "Aman & terenkripsi".
class PasswordRequirement extends StatelessWidget {
  const PasswordRequirement({super.key, required this.met});
  final bool met;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.of(context);
    final color = met ? p.ok : p.muted;
    return Row(
      children: [
        Icon(
          met ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 13,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          AppStrings.tr(context, 'Min. 8 karakter', 'Min. 8 characters'),
          style: TextStyle(fontSize: 11, color: color),
        ),
        const SizedBox(width: 10),
        Icon(Icons.shield_outlined, size: 13, color: p.muted),
        const SizedBox(width: 4),
        Text(
          AppStrings.tr(context, 'Aman & terenkripsi', 'Secure & encrypted'),
          style: TextStyle(fontSize: 11, color: p.muted),
        ),
      ],
    );
  }
}
