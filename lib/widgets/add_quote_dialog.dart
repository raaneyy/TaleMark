import 'dart:ui';

import 'package:material_ui/material_ui.dart';

Future<String?> showAddQuoteDialog(
  BuildContext context, {
  String? initialQuote,
}) {
  return showDialog<String>(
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
        backgroundColor: Colors.white,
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
                  const Row(
                    children: [
                      Icon(Icons.format_quote_rounded, size: 24, color: kInk),
                      SizedBox(width: 8),
                      Text(
                        'Tambah Kutipan',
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
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 20, color: kMuted),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: 'Tutup',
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
                  style: const TextStyle(
                    fontFamily: 'Newsreader',
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                    height: 1.45,
                    color: kInk,
                  ),
                  decoration: const InputDecoration(
                    hintText: '“Tulis kutipan yang berkesan di sini…”',
                    hintStyle: TextStyle(
                      fontFamily: 'Newsreader',
                      fontSize: 15,
                      fontStyle: FontStyle.italic,
                      color: Color(0xFF8E8E93),
                    ),
                    border: InputBorder.none,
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
                        side: const BorderSide(color: Color(0xFFD1D1D6)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Batal',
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
                        backgroundColor: kInk,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Simpan',
                        style: TextStyle(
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
    );
  }
}
