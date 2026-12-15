import 'dart:ui';
<<<<<<< HEAD
=======
import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../l10n/app_strings.dart';
>>>>>>> front-end_calvin

import 'package:material_ui/material_ui.dart';

Future<String?> showAddQuoteDialog(
  BuildContext context, {
  String? initialQuote,
<<<<<<< HEAD
}) {
  return showDialog<String>(
=======
}) async {
  final quoteCtrl = TextEditingController(text: initialQuote ?? '');
  final p = AppTheme.of(context);
  final kInk = p.ink;
  final kMuted = p.muted;
  final kChip = p.inset;
  final kBorder = p.border;

  final result = await showDialog<String>(
>>>>>>> front-end_calvin
    context: context,
    barrierColor: Colors.black38,
    builder: (ctx) => _AddQuoteDialog(initialQuote: initialQuote),
  ).then((result) {
    if (result != null && result.isNotEmpty && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kutipan berhasil disimpan!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    return result;
  });
}

class _AddQuoteDialog extends StatefulWidget {
  final String? initialQuote;

  const _AddQuoteDialog({this.initialQuote});

  @override
  State<_AddQuoteDialog> createState() => _AddQuoteDialogState();
}

class _AddQuoteDialogState extends State<_AddQuoteDialog> {
  static const kInk = Color(0xFF111111);
  static const kMuted = Color(0xFF6B6B70);
  static const kChip = Color(0xFFF7F7F8);
  static const kBorder = Color(0xFFE5E5EA);

  late final TextEditingController _quoteCtrl;

  @override
  void initState() {
    super.initState();
    _quoteCtrl = TextEditingController(text: widget.initialQuote ?? '');
  }

  @override
  void dispose() {
    _quoteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Dialog(
        backgroundColor: p.card,
        insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.format_quote_rounded, size: 24, color: kInk),
                      const SizedBox(width: 8),
                      Text(
                        AppStrings.t('Tambah Kutipan', 'Add Quote'),
                        style: TextStyle(
                          fontFamily: 'Newsreader',
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: kInk,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
<<<<<<< HEAD
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 20, color: kMuted),
=======
                    onPressed: () => Navigator.pop(ctx),
                    icon: Icon(Icons.close, size: 20, color: kMuted),
>>>>>>> front-end_calvin
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: AppStrings.t('Tutup', 'Close'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: kChip,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: kBorder),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: TextField(
                  controller: _quoteCtrl,
                  autofocus: true,
                  minLines: 4,
                  maxLines: 7,
                  style: TextStyle(
                    fontFamily: 'Newsreader',
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                    height: 1.45,
                    color: kInk,
                  ),
                  decoration: InputDecoration(
                    hintText: AppStrings.t(
                      '“Tulis kutipan yang berkesan di sini…”',
                      '“Write a memorable quote here…”',
                    ),
                    hintStyle: TextStyle(
                      fontFamily: 'Newsreader',
                      fontSize: 15,
                      fontStyle: FontStyle.italic,
                      color: kMuted,
                    ),
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        side: BorderSide(color: kBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        AppStrings.t('Batal', 'Cancel'),
                        style: TextStyle(
                          color: kInk,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final text = _quoteCtrl.text.trim();
                        if (text.isEmpty) return;
                        Navigator.pop(context, text);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: p.surfaceStrong,
                        foregroundColor: p.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        AppStrings.t('Simpan', 'Save'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
<<<<<<< HEAD
    );
=======
    ),
  );

  quoteCtrl.dispose();

  if (result != null && result.isNotEmpty) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.t(
              'Kutipan berhasil disimpan!',
              'Quote saved successfully!',
            ),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
>>>>>>> front-end_calvin
  }
}
