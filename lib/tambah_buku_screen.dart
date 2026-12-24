import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'app_theme.dart';
import 'l10n/app_strings.dart';
import 'scan_book_page.dart';
import 'services/book_service.dart';
import 'widgets/auth_widgets.dart';

class TambahBukuScreen extends StatefulWidget {
  const TambahBukuScreen({super.key});

  @override
  State<TambahBukuScreen> createState() => _TambahBukuScreenState();
}

class _TambahBukuScreenState extends State<TambahBukuScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final _isbnController = TextEditingController();
  final _judulController = TextEditingController();
  final _penulisController = TextEditingController();
  final _penerbitController = TextEditingController();
  final _tahunController = TextEditingController();
  final _halamanController = TextEditingController();

  // Bahasa buku, hanya boleh pilih satu
  final List<String> daftarBahasa = ['Bahasa Indonesia', 'English', 'Lainnya'];
  String bahasaTerpilih = 'Bahasa Indonesia';

  // Genre buku, boleh pilih lebih dari satu
  final List<String> daftarGenre = [
    'Fiksi Ilmiah',
    'Fiksi Spekulatif',
    'Distopia',
    'Romance',
    'Sastra Klasik',
    'Realisme Magis',
    'Filsafat',
    'Esai',
    'Sejarah',
    'Biografi',
    'Pengembangan Diri',
    'Lainnya',
  ];
  List<String> genreTerpilih = [];

  // Status buku, hanya boleh pilih satu
  String statusTerpilih = 'Sedang Dibaca';

  // Foto sampul (null berarti belum ada foto)
  File? fotoSampul;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _isbnController.dispose();
    _judulController.dispose();
    _penulisController.dispose();
    _penerbitController.dispose();
    _tahunController.dispose();
    _halamanController.dispose();
    super.dispose();
  }

  void _snack(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: error ? Colors.red.shade800 : null,
        ),
      );
  }

  // Saat tombol Simpan ditekan
  Future<void> simpanBuku() async {
    if (_isSubmitting) return;
    if (!formKey.currentState!.validate()) {
      _snack(AppStrings.t(
        'Masih ada kolom yang belum diisi dengan benar.',
        'Some fields are missing or invalid.',
      ));
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final res = await BookService.addBookToLibrary(
        title: _judulController.text.trim(),
        author: _penulisController.text.trim(),
        isbn: _isbnController.text.trim(),
        publisher: _penerbitController.text.trim(),
        publicationYear: int.tryParse(_tahunController.text.trim()),
        totalPages: int.tryParse(_halamanController.text.trim()),
        language: bahasaTerpilih,
        genres: genreTerpilih,
        status: statusTerpilih,
        coverImage: fotoSampul,
      );

      if (!mounted) return;

      if (res['success'] == true) {
        _snack(AppStrings.t(
          'Buku "${_judulController.text.trim()}" berhasil ditambahkan ke Pustaka',
          'Book "${_judulController.text.trim()}" added to Library',
        ));
        Navigator.pop(context, true);
      } else {
        _snack(
          '${res['message'] ?? AppStrings.t('Gagal menambahkan buku.', 'Failed to add book.')}',
          error: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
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
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _kotakInfo(),
                const SizedBox(height: 32),
                _pratinjauSampul(),
                const SizedBox(height: 32),
                _bagianInformasiUtama(),
                const SizedBox(height: 32),
                _bagianSpesifikasi(),
                const SizedBox(height: 32),
                _bagianStatus(),
                const SizedBox(height: 32),
                _tombolSimpan(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Ambil foto sampul dari kamera atau galeri
  Future<void> ambilFoto(ImageSource sumber) async {
    final picker = ImagePicker();
    final XFile? hasil = await picker.pickImage(
      source: sumber,
      maxWidth: 1200,
      imageQuality: 85,
    );
    if (hasil == null) return;
    setState(() => fotoSampul = File(hasil.path));
  }

  // ───────────── Bagian-bagian tampilan ─────────────

  // 1. Kotak info di paling atas
  Widget _kotakInfo() {
    final p = AppTheme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.inset,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.menu_book_outlined, size: 20, color: p.ink),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.t('TAMBAH BUKU MANUAL', 'ADD BOOK MANUALLY'),
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w500,
                    color: p.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppStrings.t(
                    'Buku fisik tidak terdaftar di database? Lengkapi detail karya secara manual agar dapat dimasukkan ke perpustakaan.',
                    'Not in the database? Fill in the book details manually to add it to your library.',
                  ),
                  style: TextStyle(fontSize: 12, color: p.muted, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Buka halaman Pindai, lalu isi kolom ISBN dengan hasilnya
  Future<void> pindaiIsbn() async {
    final ScannedBook? hasil = await Navigator.push<ScannedBook>(
      context,
      MaterialPageRoute(builder: (_) => const ScanBookPage()),
    );
    if (hasil == null || !mounted) return;

    setState(() => _isbnController.text = hasil.isbn);
    _snack(AppStrings.t(
      'ISBN ${hasil.isbn} berhasil diisi dari hasil pindai',
      'ISBN ${hasil.isbn} filled from scan result',
    ));
  }

  // 2. Pratinjau sampul buku dan tombol foto
  Widget _pratinjauSampul() {
    final p = AppTheme.of(context);
    final judul = _judulController.text.isEmpty
        ? AppStrings.t('Judul Buku', 'Book Title')
        : _judulController.text;
    final penulis = _penulisController.text.isEmpty
        ? AppStrings.t('Nama Penulis', 'Author Name')
        : _penulisController.text;

    return Column(
      children: [
        Container(
          width: 170,
          height: 250,
          padding: fotoSampul == null ? const EdgeInsets.all(16) : EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: p.inset,
            borderRadius: BorderRadius.circular(8),
          ),
          child: fotoSampul != null
              ? Image.file(fotoSampul!, fit: BoxFit.cover)
              : Column(
                  children: [
                    const SizedBox(height: 16),
                    Icon(Icons.photo_camera_outlined, size: 32, color: p.muted),
                    const SizedBox(height: 4),
                    Text(
                      AppStrings.t('PRATINJAU SAMPUL', 'COVER PREVIEW'),
                      style: TextStyle(fontSize: 10, letterSpacing: 1, color: p.muted),
                    ),
                    const Spacer(),
                    Text(
                      judul,
                      style: AppTheme.serif(size: 20, color: p.ink),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      penulis,
                      style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: p.muted),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Text(
                      AppStrings.t('Min. 600 × 900 px', 'Min. 600 × 900 px'),
                      style: TextStyle(fontSize: 10, color: p.muted),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _tombolAbu(
              Icons.photo_camera_outlined,
              AppStrings.t('Foto Sampul', 'Cover Photo'),
              () => ambilFoto(ImageSource.camera),
            ),
            const SizedBox(width: 12),
            _tombolAbu(
              Icons.upload_file_outlined,
              AppStrings.t('Unggah Foto', 'Upload Photo'),
              () => ambilFoto(ImageSource.gallery),
            ),
          ],
        ),
        if (fotoSampul != null)
          TextButton(
            onPressed: () => setState(() => fotoSampul = null),
            child: Text(
              AppStrings.t('Hapus foto', 'Remove photo'),
              style: const TextStyle(color: Colors.red),
            ),
          ),
      ],
    );
  }

  // Tombol abu-abu kapsul (dipakai untuk Foto Sampul & Unggah Foto)
  Widget _tombolAbu(IconData icon, String label, VoidCallback onPressed) {
    final p = AppTheme.of(context);
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: TextButton.styleFrom(
        backgroundColor: p.inset,
        foregroundColor: p.ink,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: const StadiumBorder(),
      ),
    );
  }

  // Judul bagian, contoh: "Informasi Utama Karya"
  Widget _judulBagian(String teks) {
    return Text(teks, style: AppTheme.serif(size: 22, color: AppTheme.palette.ink));
  }

  // Label di atas kolom. wajib = true menampilkan tanda * merah
  Widget _label(String teks, {bool wajib = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          FieldLabel(teks),
          if (wajib) const Text(' *', style: TextStyle(color: Colors.red)),
        ],
      ),
    );
  }

  // 3. Informasi Utama Karya
  Widget _bagianInformasiUtama() {
    final p = AppTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _judulBagian(AppStrings.t('Informasi Utama Karya', 'Main Book Info'))),
            Text(
              AppStrings.t('WAJIB DIISI *', 'REQUIRED *'),
              style: TextStyle(fontSize: 11, letterSpacing: 0.8, color: p.muted),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // ISBN (opsional)
        Row(
          children: [
            Expanded(child: _label(AppStrings.t('ISBN / Nomor Barcode', 'ISBN / Barcode Number'))),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                AppStrings.t('Opsional', 'Optional'),
                style: TextStyle(fontSize: 12, color: p.muted),
              ),
            ),
          ],
        ),
        TextFormField(
          controller: _isbnController,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: AppStrings.t('Contoh: 978-602-03-8594-5', 'e.g. 978-602-03-8594-5'),
            suffixIcon: Padding(
              padding: const EdgeInsets.all(6),
              child: TextButton.icon(
                onPressed: pindaiIsbn,
                icon: const Icon(Icons.qr_code_scanner, size: 16),
                label: Text(AppStrings.t('Pindai', 'Scan')),
                style: TextButton.styleFrom(
                  backgroundColor: p.track,
                  foregroundColor: p.ink,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
              ),
            ),
          ),
          validator: (String? value) {
            if (value == null || value.isEmpty) return null;
            final angka = value.replaceAll('-', '').replaceAll(' ', '');
            if (angka.length != 13) {
              return AppStrings.t('ISBN harus terdiri dari 13 digit', 'ISBN must be 13 digits');
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Judul (wajib)
        _label(AppStrings.t('Judul Lengkap Buku', 'Full Book Title'), wajib: true),
        TextFormField(
          controller: _judulController,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(
            hintText: AppStrings.t(
              'Masukkan judul lengkap beserta subjudul...',
              'Enter the full title including subtitle...',
            ),
          ),
          onChanged: (_) => setState(() {}),
          validator: (String? value) {
            if (value == null || value.trim().isEmpty) {
              return AppStrings.t('Judul buku wajib diisi', 'Book title is required');
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Penulis (wajib)
        _label(AppStrings.t('Penulis / Pengarang Utama', 'Author / Main Writer'), wajib: true),
        TextFormField(
          controller: _penulisController,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(
            hintText: AppStrings.t('Misal: Pramoedya Ananta Toer', 'e.g. Pramoedya Ananta Toer'),
          ),
          onChanged: (_) => setState(() {}),
          validator: (String? value) {
            if (value == null || value.trim().isEmpty) {
              return AppStrings.t('Nama penulis wajib diisi', 'Author name is required');
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Penerbit & Tahun Terbit
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label(AppStrings.t('Penerbit', 'Publisher')),
                  TextFormField(
                    controller: _penerbitController,
                    decoration: InputDecoration(
                      hintText: AppStrings.t('Gramedia Pustaka', 'Penguin Books'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label(AppStrings.t('Tahun Terbit', 'Publication Year')),
                  TextFormField(
                    controller: _tahunController,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: '2024'),
                    validator: (String? value) {
                      if (value == null || value.isEmpty) return null;
                      final tahun = int.tryParse(value);
                      final tahunIni = DateTime.now().year;
                      if (tahun == null) {
                        return AppStrings.t('Harus berupa angka', 'Must be a number');
                      }
                      if (tahun < 1000 || tahun > tahunIni) {
                        return AppStrings.t('Tahun tidak valid', 'Invalid year');
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // 4. Spesifikasi Fisik & Bacaan
  Widget _bagianSpesifikasi() {
    final p = AppTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _judulBagian(AppStrings.t('Spesifikasi Fisik & Bacaan', 'Physical & Reading Details')),
        const SizedBox(height: 20),

        // Total halaman (wajib)
        _label(AppStrings.t('Total Halaman', 'Total Pages'), wajib: true),
        TextFormField(
          controller: _halamanController,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: AppStrings.t('Misal: 384', 'e.g. 384'),
            suffixText: AppStrings.t('Hlm', 'Pg'),
            helperText: AppStrings.t(
              'Dibutuhkan untuk sinkronisasi persentase baca dan sesi timer TaleMark.',
              'Needed to sync reading percentage and TaleMark timer sessions.',
            ),
            helperMaxLines: 2,
          ),
          validator: (String? value) {
            if (value == null || value.isEmpty) {
              return AppStrings.t('Total halaman wajib diisi', 'Total pages is required');
            }
            final halaman = int.tryParse(value);
            if (halaman == null) {
              return AppStrings.t('Masukkan angka bulat, contoh: 384', 'Enter a whole number, e.g. 384');
            }
            if (halaman < 1) return AppStrings.t('Minimal 1 halaman', 'Minimum 1 page');
            if (halaman > 5000) return AppStrings.t('Maksimal 5000 halaman', 'Maximum 5000 pages');
            return null;
          },
        ),
        const SizedBox(height: 20),

        // Bahasa (pilih satu)
        _label(AppStrings.t('Bahasa Teks', 'Text Language')),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final bahasa in daftarBahasa)
              ChoiceChip(
                label: Text(bahasa),
                selected: bahasaTerpilih == bahasa,
                onSelected: (_) => setState(() => bahasaTerpilih = bahasa),
                showCheckmark: false,
                selectedColor: p.surfaceStrong,
                backgroundColor: p.inset,
                side: BorderSide.none,
                shape: const StadiumBorder(),
                labelStyle: TextStyle(
                  color: bahasaTerpilih == bahasa ? p.onPrimary : p.ink,
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),

        // Genre (boleh lebih dari satu)
        _label(AppStrings.t('Genre / Tema Sastra', 'Genre / Literary Theme')),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final genre in daftarGenre)
              FilterChip(
                label: Text(genre),
                selected: genreTerpilih.contains(genre),
                onSelected: (dipilih) {
                  setState(() {
                    if (dipilih) {
                      genreTerpilih.add(genre);
                    } else {
                      genreTerpilih.remove(genre);
                    }
                  });
                },
                selectedColor: p.selectedTileBg,
                backgroundColor: p.inset,
                labelStyle: TextStyle(color: p.ink),
                side: BorderSide.none,
                shape: const StadiumBorder(),
              ),
          ],
        ),
      ],
    );
  }

  // 5. Status Buku
  Widget _bagianStatus() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _judulBagian(AppStrings.t('Status Buku', 'Book Status')),
        const SizedBox(height: 16),
        _label(AppStrings.t('Tambahkan di Pustaka', 'Add to Library')),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _kartuStatus(
                Icons.menu_book_outlined,
                'Sedang Dibaca',
                AppStrings.t('Sedang Dibaca', 'Reading'),
                null,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _kartuStatus(
                Icons.bookmark_add_outlined,
                'Akan Dibaca (TBR)',
                AppStrings.t('Ingin Dibaca', 'Want to Read'),
                null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _kartuStatus(
                Icons.check_circle_outline,
                'Sudah Selesai',
                AppStrings.t('Selesai', 'Finished'),
                AppStrings.t('Arsip catatan & rating', 'Archive notes & rating'),
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(child: SizedBox()),
          ],
        ),
      ],
    );
  }

  // Kartu pilihan status. value = nilai yang disimpan ke backend,
  // label = teks yang tampil di layar.
  Widget _kartuStatus(IconData icon, String value, String label, String? keterangan) {
    final p = AppTheme.of(context);
    final dipilih = statusTerpilih == value;
    final warnaTeks = dipilih ? p.onPrimary : p.ink;

    return InkWell(
      onTap: () => setState(() => statusTerpilih = value),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: dipilih ? p.surfaceStrong : p.inset,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: warnaTeks),
            const SizedBox(height: 6),
            Text(label, style: TextStyle(fontSize: 13, color: warnaTeks)),
            if (keterangan != null)
              Text(
                keterangan,
                style: TextStyle(
                  fontSize: 11,
                  color: dipilih ? p.onPrimary.withAlpha(190) : p.muted,
                ),
              ),
          ],
        ),
      ),
    );
  }

  // 6. Tombol Simpan
  Widget _tombolSimpan() {
    final p = AppTheme.of(context);
    return ElevatedButton.icon(
      onPressed: _isSubmitting ? null : simpanBuku,
      icon: _isSubmitting
          ? SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: p.onPrimary,
              ),
            )
          : const Icon(Icons.bookmark_border),
      label: Text(
        _isSubmitting
            ? AppStrings.t('Menyimpan...', 'Saving...')
            : AppStrings.t('Simpan & Tambahkan ke Pustaka', 'Save & Add to Library'),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: p.surfaceStrong,
        foregroundColor: p.onPrimary,
        shape: const StadiumBorder(),
      ),
    );
  }
}