import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import '../app_theme.dart';

/// Template dialog buat TaleMark. Isinya: latar blur, kotak sesuai tema, judul pake font serif, tombol kembali, dan tombol bertumpuk.
/// Gaya yang sama dengan dialog Lupa Password & konfirmasi Logout. Dilakuin biar konsisten
Future<T?> showTaleMarkDialog<T>({
  required BuildContext context,
  required String judul,
  String? pesan, // teks penjelasan (opsional)
  Widget? isi, // isian tambahan, misalnya kolom ketik (opsional)
  required List<Widget> tombol,
}) {
  return showDialog<T>(
    context: context,
    barrierColor: Colors.black26,
    builder: (ctx) {
      final p = AppTheme.of(ctx);
      return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Dialog(
          backgroundColor: p.card,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Tombol kembali (←)
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: Icon(Icons.arrow_back, size: 20, color: p.ink),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  judul,
                  style: AppTheme.serif(size: 26, color: p.ink),
                  textAlign: TextAlign.center,
                ),
                if (pesan != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    pesan,
                    style: TextStyle(fontSize: 14, color: p.muted),
                    textAlign: TextAlign.center,
                  ),
                ],
                if (isi != null) ...[
                  const SizedBox(height: 24),
                  isi,
                ],
                const SizedBox(height: 24),
                // Tombol - tombol disusun ke bawah dengan jarak 8
                for (int i = 0; i < tombol.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  tombol[i],
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Tombol utama dialog mengikuti tema aktif di app_theme.dart
class TombolDialogUtama extends StatelessWidget {
  const TombolDialogUtama({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.of(context);
    final style = ElevatedButton.styleFrom(
      backgroundColor: p.surfaceStrong,
      foregroundColor: p.onPrimary,
    );
    if (icon == null) {
      return ElevatedButton(
        style: style,
        onPressed: onPressed,
        child: Text(label),
      );
    }
    return ElevatedButton.icon(
      style: style,
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
    );
  }
}

/// Tombol kedua dialog berwarna sesuai tema
class TombolDialogKedua extends StatelessWidget {
  const TombolDialogKedua({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.of(context);
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: p.inset,
        foregroundColor: p.ink,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(label),
    );
  }
}
