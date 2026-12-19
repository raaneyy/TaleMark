part of 'feed.dart';

// ═══════════════════════════════════════════════════════════════
//  10. RICH-TEXT RINGAN INLINE (**tebal**, *miring*, __garis bawah__)
// ═══════════════════════════════════════════════════════════════

class _RichToken {
  final String text;
  final int start;
  final int end;
  final bool isMarker;
  final bool bold;
  final bool italic;
  final bool underline;

  const _RichToken({
    required this.text,
    required this.start,
    required this.end,
    required this.isMarker,
    required this.bold,
    required this.italic,
    required this.underline,
  });
}

class _RichStyleFlags {
  final bool bold;
  final bool italic;
  final bool underline;

  const _RichStyleFlags({
    this.bold = false,
    this.italic = false,
    this.underline = false,
  });
}

bool _isRichSpace(String ch) =>
    ch == ' ' || ch == '\t' || ch == '\n' || ch == '\r';

int _countSingleStars(String s) {
  int count = 0;
  for (int i = 0; i < s.length; i++) {
    if (s[i] == '*') {
      if (i + 1 < s.length && s[i + 1] == '*') {
        while (i + 1 < s.length && s[i + 1] == '*') {
          i++;
        }
      } else {
        count++;
      }
    }
  }
  return count;
}

int _findClosingMultiMarker(String text, int contentStart, String marker) {
  if (contentStart >= text.length) return -1;
  if (_isRichSpace(text[contentStart]) || text[contentStart] == marker[0]) {
    return -1;
  }

  int searchFrom = contentStart;
  while (searchFrom < text.length) {
    int idx = text.indexOf(marker, searchFrom);
    if (idx == -1) return -1;

    // Hanya geser 1 langkah bila bertemu tepat 3 bintang (***)
    // dan di dalamnya memang ada pembuka miring tunggal (*), mis. **halo *dunia***
    if (marker == '**' &&
        idx + 2 < text.length &&
        text[idx + 2] == '*' &&
        (idx + 3 >= text.length || text[idx + 3] != '*')) {
      final inner = text.substring(contentStart, idx);
      if (_countSingleStars(inner).isOdd) {
        idx += 1;
      }
    }

    if (idx > contentStart && !_isRichSpace(text[idx - 1])) {
      return idx;
    }
    searchFrom = idx + 1;
  }
  return -1;
}

int _findClosingSingleStar(String text, int contentStart) {
  if (contentStart >= text.length) return -1;
  if (_isRichSpace(text[contentStart]) || text[contentStart] == '*') {
    return -1;
  }

  bool inDouble = false;
  for (int pos = contentStart; pos < text.length; pos++) {
    if (pos + 1 < text.length && text[pos] == '*' && text[pos + 1] == '*') {
      inDouble = !inDouble;
      pos += 1;
      continue;
    }
    if (!inDouble && text[pos] == '*') {
      if (pos > contentStart && !_isRichSpace(text[pos - 1])) {
        return pos;
      }
      return -1;
    }
  }
  return -1;
}

void _tokenizeRichRange(
  String text, {
  required int offset,
  required bool bold,
  required bool italic,
  required bool underline,
  required List<_RichToken> out,
}) {
  int i = 0;
  int bufStart = 0;
  final buffer = StringBuffer();

  void flush() {
    if (buffer.isEmpty) return;
    final chunk = buffer.toString();
    out.add(
      _RichToken(
        text: chunk,
        start: offset + bufStart,
        end: offset + bufStart + chunk.length,
        isMarker: false,
        bold: bold,
        italic: italic,
        underline: underline,
      ),
    );
    buffer.clear();
  }

  void addMarker(String m, int localPos) {
    out.add(
      _RichToken(
        text: m,
        start: offset + localPos,
        end: offset + localPos + m.length,
        isMarker: true,
        bold: bold,
        italic: italic,
        underline: underline,
      ),
    );
  }

  while (i < text.length) {
    // 1. Gabungan tebal + miring (***...***)
    if ((!bold || !italic) && text.startsWith('***', i)) {
      final closeIdx = _findClosingMultiMarker(text, i + 3, '***');
      if (closeIdx != -1) {
        flush();
        addMarker('***', i);
        _tokenizeRichRange(
          text.substring(i + 3, closeIdx),
          offset: offset + i + 3,
          bold: true,
          italic: true,
          underline: underline,
          out: out,
        );
        addMarker('***', closeIdx);
        i = closeIdx + 3;
        bufStart = i;
        continue;
      }
    }

    // 2. Tebal (**...**)
    if (!bold && text.startsWith('**', i)) {
      final closeIdx = _findClosingMultiMarker(text, i + 2, '**');
      if (closeIdx != -1) {
        flush();
        addMarker('**', i);
        _tokenizeRichRange(
          text.substring(i + 2, closeIdx),
          offset: offset + i + 2,
          bold: true,
          italic: italic,
          underline: underline,
          out: out,
        );
        addMarker('**', closeIdx);
        i = closeIdx + 2;
        bufStart = i;
        continue;
      }
    }

    // 3. Garis bawah (__...__)
    if (!underline && text.startsWith('__', i)) {
      final closeIdx = _findClosingMultiMarker(text, i + 2, '__');
      if (closeIdx != -1) {
        flush();
        addMarker('__', i);
        _tokenizeRichRange(
          text.substring(i + 2, closeIdx),
          offset: offset + i + 2,
          bold: bold,
          italic: italic,
          underline: true,
          out: out,
        );
        addMarker('__', closeIdx);
        i = closeIdx + 2;
        bufStart = i;
        continue;
      }
    }

    // 4. Miring (*...*)
    if (!italic && text[i] == '*' && !text.startsWith('**', i)) {
      final closeIdx = _findClosingSingleStar(text, i + 1);
      if (closeIdx != -1) {
        flush();
        addMarker('*', i);
        _tokenizeRichRange(
          text.substring(i + 1, closeIdx),
          offset: offset + i + 1,
          bold: bold,
          italic: true,
          underline: underline,
          out: out,
        );
        addMarker('*', closeIdx);
        i = closeIdx + 1;
        bufStart = i;
        continue;
      }
    }

    if (buffer.isEmpty) {
      bufStart = i;
    }
    buffer.write(text[i]);
    i++;
  }

  flush();
}

List<_RichToken> _parseRichTokens(String text) {
  final tokens = <_RichToken>[];
  if (text.isEmpty) return tokens;
  _tokenizeRichRange(
    text,
    offset: 0,
    bold: false,
    italic: false,
    underline: false,
    out: tokens,
  );
  return tokens;
}

TextStyle _applyRichStyle(
  TextStyle base, {
  required bool bold,
  required bool italic,
  required bool underline,
}) {
  return base.copyWith(
    fontWeight: bold ? FontWeight.w700 : (base.fontWeight ?? FontWeight.w400),
    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    decoration: underline ? TextDecoration.underline : TextDecoration.none,
  );
}

// Menghapus penanda format untuk mengecek apakah teks benar-benar berisi huruf/kata
String _stripRichMarkers(String raw) {
  final tokens = _parseRichTokens(raw);
  final buf = StringBuffer();
  for (final t in tokens) {
    if (!t.isMarker) buf.write(t.text);
  }
  return buf.toString();
}

// Mengubah penanda inline TaleMark menjadi format rapi bawaan WhatsApp
String _formatQuoteForWhatsApp(String raw) {
  if (raw.isEmpty) return '';
  final tokens = _parseRichTokens(raw);
  final buf = StringBuffer();
  bool prevEndedWithFormatMarker = false;

  for (final t in tokens) {
    if (t.isMarker) continue;
    final chunk = t.text;
    final trimmed = chunk.trim();

    if (trimmed.isEmpty || (!t.bold && !t.italic)) {
      buf.write(chunk);
      prevEndedWithFormatMarker = false;
      continue;
    }

    final leadCount = chunk.length - chunk.trimLeft().length;
    final trailCount = chunk.length - chunk.trimRight().length;
    final lead = chunk.substring(0, leadCount);
    final trail = chunk.substring(chunk.length - trailCount);

    // Beri spasi pemisah jika segmen sebelumnya diakhiri penanda format WhatsApp
    if (prevEndedWithFormatMarker && lead.isEmpty) {
      buf.write(' ');
    }

    final safeInner = trimmed.replaceAll('*', '').replaceAll('_', '');
    if (safeInner.isEmpty) {
      buf.write(chunk);
      prevEndedWithFormatMarker = false;
      continue;
    }

    if (t.bold && t.italic) {
      buf.write('$lead*_${safeInner}_*$trail');
    } else if (t.bold) {
      buf.write('$lead*$safeInner*$trail');
    } else if (t.italic) {
      buf.write('${lead}_${safeInner}_$trail');
    }

    prevEndedWithFormatMarker = trail.isEmpty;
  }

  return buf.toString();
}

// Widget penampil kutipan/caption di kartu Feed, Profil, Tersimpan, & Pencarian
class _RichQuoteText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final String? prefix;
  final String? suffix;

  const _RichQuoteText({
    required this.text,
    required this.style,
    this.prefix,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = _parseRichTokens(text);
    final spans = <InlineSpan>[];

    if (prefix != null && prefix!.isNotEmpty) {
      spans.add(TextSpan(text: prefix, style: style));
    }

    for (final t in tokens) {
      if (t.isMarker) continue;
      spans.add(
        TextSpan(
          text: t.text,
          style: _applyRichStyle(
            style,
            bold: t.bold,
            italic: t.italic,
            underline: t.underline,
          ),
        ),
      );
    }

    if (suffix != null && suffix!.isNotEmpty) {
      spans.add(TextSpan(text: suffix, style: style));
    }

    return Text.rich(TextSpan(style: style, children: spans));
  }
}

// Pengontrol TextField kustom: me-render gaya B / I / U secara langsung saat mengetik
class _RichQuoteController extends TextEditingController {
  _RichQuoteController({super.text});

  int _countCharLeft(String s, int pos, String ch) {
    int n = 0;
    while (pos - 1 - n >= 0 && s[pos - 1 - n] == ch) {
      n++;
    }
    return n;
  }

  int _countCharRight(String s, int pos, String ch) {
    int n = 0;
    while (pos + n < s.length && s[pos + n] == ch) {
      n++;
    }
    return n;
  }

  bool _isWrappedOutside(String s, int start, int end, String marker) {
    if (marker == '*') {
      final left = _countCharLeft(s, start, '*');
      final right = _countCharRight(s, end, '*');
      return (left == 1 && right == 1) || (left == 3 && right == 3);
    }
    if (marker == '**') {
      final left = _countCharLeft(s, start, '*');
      final right = _countCharRight(s, end, '*');
      return left >= 2 && right >= 2;
    }
    final mLen = marker.length;
    return start >= mLen &&
        end + mLen <= s.length &&
        s.substring(start - mLen, start) == marker &&
        s.substring(end, end + mLen) == marker;
  }

  // Mendeteksi tombol B / I / U mana yang sedang aktif pada posisi kursor atau teks yang diblok
  _RichStyleFlags getActiveStyles() {
    final fullText = text;
    final sel = selection;
    if (!sel.isValid) return const _RichStyleFlags();

    final pos = sel.isCollapsed ? sel.baseOffset : sel.start;

    // Cek jika kursor berada tepat di tengah penanda kosong (mis. **|** atau *|* atau __|__)
    if (sel.isCollapsed) {
      final leftStars = _countCharLeft(fullText, pos, '*');
      final rightStars = _countCharRight(fullText, pos, '*');
      final emptyBold = leftStars >= 2 && rightStars >= 2;
      final emptyItalic =
          (leftStars == 1 && rightStars == 1) ||
          (leftStars == 3 && rightStars == 3);
      final emptyUnderline =
          pos >= 2 &&
          pos + 2 <= fullText.length &&
          fullText.substring(pos - 2, pos) == '__' &&
          fullText.substring(pos, pos + 2) == '__';

      if (emptyBold || emptyItalic || emptyUnderline) {
        return _RichStyleFlags(
          bold: emptyBold,
          italic: emptyItalic,
          underline: emptyUnderline,
        );
      }
    }

    final tokens = _parseRichTokens(fullText);
    for (final t in tokens) {
      if (t.isMarker) continue;
      if (pos >= t.start && pos <= t.end) {
        return _RichStyleFlags(
          bold: t.bold,
          italic: t.italic,
          underline: t.underline,
        );
      }
    }

    return const _RichStyleFlags();
  }

  // Memasang atau melepas format (** untuk B, * untuk I, __ untuk U)
  void toggleFormat(String marker) {
    final fullText = text;
    final sel = selection;
    final mLen = marker.length;

    if (!sel.isValid) {
      final newText = '$fullText$marker$marker';
      value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: fullText.length + mLen),
      );
      return;
    }

    final start = sel.start;
    final end = sel.end;

    // 1. Jika tidak ada teks yang diblok (hanya kursor)
    if (start == end) {
      if (_isWrappedOutside(fullText, start, start, marker)) {
        final newText =
            fullText.substring(0, start - mLen) +
            fullText.substring(start + mLen);
        value = TextEditingValue(
          text: newText,
          selection: TextSelection.collapsed(offset: start - mLen),
        );
        return;
      }

      // Jika kursor tepat sebelum penanda tutup, lompat keluar agar bisa lanjut ketik normal
      if (marker == '*') {
        final rightStars = _countCharRight(fullText, start, '*');
        if (rightStars == 1 || rightStars == 3) {
          value = value.copyWith(
            selection: TextSelection.collapsed(offset: start + 1),
          );
          return;
        }
      } else if (marker == '**') {
        final rightStars = _countCharRight(fullText, start, '*');
        if (rightStars == 2) {
          value = value.copyWith(
            selection: TextSelection.collapsed(offset: start + 2),
          );
          return;
        }
        if (rightStars == 3) {
          value = value.copyWith(
            selection: TextSelection.collapsed(offset: start + 3),
          );
          return;
        }
      } else if (start + mLen <= fullText.length &&
          fullText.substring(start, start + mLen) == marker) {
        value = value.copyWith(
          selection: TextSelection.collapsed(offset: start + mLen),
        );
        return;
      }

      // Jika kursor menempel tepat di belakang penanda tutup tanpa spasi, beri 1 spasi pemisah
      final ch = marker[0];
      final charLeft = start > 0 ? fullText[start - 1] : '';
      final charRight = start < fullText.length ? fullText[start] : '';
      final needSpaceBefore = charLeft == ch && charRight != ch;
      final prefix = needSpaceBefore ? ' ' : '';

      final newText =
          '${fullText.substring(0, start)}$prefix$marker$marker${fullText.substring(start)}';
      value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(
          offset: start + prefix.length + mLen,
        ),
      );
      return;
    }

    // 2. Jika ada sebagian teks yang diblok
    final selected = fullText.substring(start, end);

    // 2a. Penanda persis berada di luar kata yang diblok -> lepas format
    if (_isWrappedOutside(fullText, start, end, marker)) {
      final newText =
          fullText.substring(0, start - mLen) +
          selected +
          fullText.substring(end + mLen);
      value = TextEditingValue(
        text: newText,
        selection: TextSelection(
          baseOffset: start - mLen,
          extentOffset: end - mLen,
        ),
      );
      return;
    }

    // 2b. Penanda ikut terblok di dalam pilihan -> lepas format
    final wrappedInside = selected.length > mLen * 2 &&
        selected.startsWith(marker) &&
        selected.endsWith(marker) &&
        !(marker == '*' && selected.startsWith('**') && selected.endsWith('**'));
    if (wrappedInside) {
      final inner = selected.substring(mLen, selected.length - mLen);
      final newText =
          fullText.substring(0, start) + inner + fullText.substring(end);
      value = TextEditingValue(
        text: newText,
        selection: TextSelection(
          baseOffset: start,
          extentOffset: start + inner.length,
        ),
      );
      return;
    }

    // 2c. Bungkus kata yang diblok (biarkan spasi tepi tetap di luar penanda)
    final leadingSpaces = selected.length - selected.trimLeft().length;
    final trailingSpaces = selected.length - selected.trimRight().length;
    final coreStart = start + leadingSpaces;
    final coreEnd = end - trailingSpaces;
    if (coreStart >= coreEnd) return;

    final core = fullText.substring(coreStart, coreEnd);
    final newText =
        '${fullText.substring(0, coreStart)}$marker$core$marker${fullText.substring(coreEnd)}';
    value = TextEditingValue(
      text: newText,
      selection: TextSelection(
        baseOffset: coreStart + mLen,
        extentOffset: coreStart + mLen + core.length,
      ),
    );
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final base = style ?? const TextStyle();
    final markerStyle = base.copyWith(
      color: const Color(0x556B6B70),
      fontWeight: FontWeight.w400,
      fontStyle: FontStyle.normal,
      decoration: TextDecoration.none,
    );

    final tokens = _parseRichTokens(text);
    final spans = <InlineSpan>[];

    for (final t in tokens) {
      if (t.isMarker) {
        spans.add(TextSpan(text: t.text, style: markerStyle));
      } else {
        spans.add(
          TextSpan(
            text: t.text,
            style: _applyRichStyle(
              base,
              bold: t.bold,
              italic: t.italic,
              underline: t.underline,
            ),
          ),
        );
      }
    }

    return TextSpan(style: base, children: spans);
  }
}

// Tombol format B / I / U di jendela Bagikan Kutipan
class _FmtButton extends StatelessWidget {
  final Widget child;
  final bool active;
  final String tooltip;
  final VoidCallback? onTap;

  const _FmtButton({
    required this.child,
    required this.active,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        canRequestFocus: false,
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          width: 40,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? _ink : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: active ? Colors.white : _ink),
            child: child,
          ),
        ),
      ),
    );
  }
}