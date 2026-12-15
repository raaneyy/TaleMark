import 'package:material_ui/material_ui.dart';

import 'dart:async';

import 'app_theme.dart';
import 'l10n/app_strings.dart';
import 'widgets/talemark_dialog.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  // Data dummy buku (nanti diganti data asli dari database)
  final String judulBuku = 'Klara and the Sun';
  final String penulis = 'Kazuo Ishiguro';
  final String penerbit = 'Faber & Faber';
  final int halamanSekarang = 238;
  final int totalHalaman = 304;
  final String estimasiSisa = '~42m left';

  String get _estimasiSisaText => AppStrings.t('Sisa ~42 mnt', '~42m left');

  // Data dummy timer
  int targetMenit = 25;
  int sisaDetik = 25 * 60; // 25 menit = 1500 detik
  bool sedangBerjalan = false;
  Timer? _timer; // "alarm" yang berbunyi tiap 1 detik
  final _durasiController = TextEditingController();
  final GlobalKey<FormState> _durasiFormKey = GlobalKey<FormState>();

  // Mengubah detik menjadi format "MENIT:DETIK"
  String formatWaktu(int totalDetik) {
    int menit = totalDetik ~/ 60; // ~/ = pembagian bulat
    int detik = totalDetik % 60; // % = sisa bagi
    String m = menit.toString().padLeft(2, '0');
    String d = detik.toString().padLeft(2, '0');
    return '$m:$d';
  }

  // start atau pause timer
  void mulaiAtauJeda() {
    if (sedangBerjalan) {
      // Sedang jalan ya bisa pause
      _timer?.cancel();
      setState(() {
        sedangBerjalan = false;
      });
    } else {
      // Kalau waktu sudah habis, jangan mulai lagi
      if (sisaDetik == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppStrings.t(
                'Waktu sudah habis. Tekan ↻ untuk mengulang.',
                'Time is up. Tap ↻ to restart.',
              ),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      // Sedang diam ya bisa start
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          sisaDetik--; // kurangi 1 detik
        });

        // coba cek: apakah waktunya tepat habis?
        if (sisaDetik == 0) {
          timer.cancel();
          setState(() {
            sedangBerjalan = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppStrings.t(
                  'Sesi membaca selesai! 🎉',
                  'Reading session finished! 🎉',
                ),
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      });
      setState(() {
        sedangBerjalan = true;
      });
    }
  }

  // Kembalikan timer ke awal (RESET)
  void resetTimer() {
    ScaffoldMessenger.of(
      context,
    ).hideCurrentSnackBar(); // untuk menyembunyikan snackbar yang masih tampil
    _timer?.cancel();
    setState(() {
      sedangBerjalan = false;
      sisaDetik = targetMenit * 60;
    });
  }

  // Akhiri sesi membaca (konfirmasi)
  Future<void> stopTimer() async {
    bool tadiBerjalan = sedangBerjalan; // ingat: tadi timer jalan atau tidak
    _timer?.cancel();
    setState(() {
      sedangBerjalan = false;
    });

    int detikDibaca = targetMenit * 60 - sisaDetik;

    final String? pilihan = await showTaleMarkDialog<String>(
      context: context,
      judul: AppStrings.t('Akhiri sesi membaca?', 'End reading session?'),
      pesan: AppStrings.t(
        'Kamu sudah membaca selama ${formatWaktu(detikDibaca)}.',
        'You have been reading for ${formatWaktu(detikDibaca)}.',
      ),
      tombol: [
        TombolDialogUtama(
          label: AppStrings.t('Akhiri sesi', 'End session'),
          icon: Icons.stop_rounded,
          onPressed: () => Navigator.pop(context, 'akhiri'),
        ),
        TombolDialogKedua(
          label: AppStrings.t('Lanjutkan membaca', 'Continue reading'),
          onPressed: () => Navigator.pop(context, 'lanjut'),
        ),
      ],
    );

    if (!mounted) return; // halaman sudah ditutup, tidak perlu lanjut

    if (pilihan == 'akhiri') {
      Navigator.pop(context); // kembali ke Home
    } else if (tadiBerjalan) {
      // "Lanjutkan", tombol ←, atau ketuk di luar kotak → timer jalan lagi
      mulaiAtauJeda();
    }
  }

  // Matikan timer pas halaman ditutup
  @override
  void dispose() {
    _timer?.cancel();
    _durasiController.dispose();
    super.dispose();
  }

  // Custom durasi membaca (inputan)
  void aturDurasi() {
    // Durasi hanya boleh diganti saat timer tidak berjalan
    if (sedangBerjalan) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.t(
              'Jeda timer dulu sebelum mengubah durasi',
              'Pause the timer before changing the duration',
            ),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Isi awal kolom dengan durasi yang sedang dipakai
    _durasiController.text = targetMenit.toString();

    showTaleMarkDialog(
      context: context,
      judul: AppStrings.t('Atur durasi membaca', 'Set reading duration'),
      pesan: AppStrings.t(
        'Masukkan durasi antara 1 sampai 180 menit.',
        'Enter a duration between 1 and 180 minutes.',
      ),
      isi: Form(
        key: _durasiFormKey,
        child: TextFormField(
          controller: _durasiController,
          keyboardType: TextInputType.number,
          autofocus: true,
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            hintText: AppStrings.t('Contoh: 30', 'Example: 30'),
            suffixText: AppStrings.t('menit', 'min'),
          ),
          validator: (String? value) {
            if (value == null || value.isEmpty) {
              return AppStrings.t(
                'Durasi tidak boleh kosong',
                'Duration cannot be empty',
              );
            }
            int? menit = int.tryParse(value);
            if (menit == null) {
              return AppStrings.t(
                'Masukkan angka bulat, contoh: 30',
                'Enter a whole number, e.g. 30',
              );
            }
            if (menit < 1) {
              return AppStrings.t('Minimal 1 menit', 'Minimum 1 minute');
            }
            if (menit > 180) {
              return AppStrings.t('Maksimal 180 menit', 'Maximum 180 minutes');
            }
            return null;
          },
        ),
      ),
      tombol: [
        TombolDialogUtama(
          label: AppStrings.t('Simpan', 'Save'),
          onPressed: () {
            if (_durasiFormKey.currentState!.validate()) {
              int menit = int.parse(_durasiController.text);
              setState(() {
                targetMenit = menit;
                sisaDetik = menit * 60;
              });
              Navigator.pop(context);
            }
          },
        ),
        TombolDialogKedua(
          label: AppStrings.t('Batal', 'Cancel'),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.of(context);
    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(), // tombol back yang panah itu bakal muncul otomatis
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              _infoBacaan(p),
              const SizedBox(height: 60),
              _lingkaranTimer(p),
              const SizedBox(height: 40),
              _tombolKontrol(p),
              const SizedBox(height: 40),
<<<<<<< HEAD
              // _kartuProgres(),
=======
              _kartuProgres(p),
>>>>>>> front-end_calvin
            ],
          ),
        ),
      ),
    );
  }

  // Info buku yang sedang dibaca + suasana
  Widget _infoBacaan(AppPalette p) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: p.inset,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(Icons.menu_book_outlined, size: 16, color: p.ink),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    AppStrings.t(
                      'Membaca: $judulBuku · $penulis',
                      'Reading: $judulBuku · $penulis',
                    ),
                    style: TextStyle(fontSize: 12, color: p.ink),
                    overflow: TextOverflow
                        .ellipsis, // teksnya kalau kepanjangan jadi ...
                  ),
                ),
              ],
            ),
          ),
        ),
<<<<<<< HEAD
=======
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: p.inset,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Icon(Icons.cloud_outlined, size: 16, color: p.muted),
              const SizedBox(width: 6),
              Text(
                AppStrings.t('Hujan Tenang', 'Soft Rain'),
                style: TextStyle(fontSize: 12, color: p.muted),
              ),
            ],
          ),
        ),
>>>>>>> front-end_calvin
      ],
    );
  }

  // Lingkaran timer di tengah
  Widget _lingkaranTimer(AppPalette p) {
    return Container(
      width: 230,
      height: 230,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: p.ink, width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            AppStrings.t('FOKUS MEMBACA', 'DEEP READING'),
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1,
              color: p.muted,
            ),
          ),
          Text(
            formatWaktu(sisaDetik),
            style: AppTheme.serif(size: 56, color: p.ink),
          ),
          InkWell(
            onTap: aturDurasi,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStrings.t(
                    'Target: $targetMenit mnt',
                    'Target: $targetMenit min',
                  ),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: p.ink,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.edit_outlined, size: 14, color: p.ink),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Tombol Stop, Pause/Play, Reset
  Widget _tombolKontrol(AppPalette p) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _tombolKecil(p, Icons.stop_outlined, stopTimer),
        const SizedBox(width: 24),
        InkWell(
          onTap: mulaiAtauJeda,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: p.surfaceStrong,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              sedangBerjalan ? Icons.pause : Icons.play_arrow,
              color: p.onPrimary,
              size: 30,
            ),
          ),
        ),
        const SizedBox(width: 24),
        _tombolKecil(p, Icons.refresh, resetTimer),
      ],
    );
  }

  // Tombol abu-abu kecil, dipakai dua kali, pas: stop sama reset
  Widget _tombolKecil(AppPalette p, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: p.inset,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 20, color: p.ink),
      ),
    );
  }
<<<<<<< HEAD
=======

  // kartu progres buku
  Widget _kartuProgres(AppPalette p) {
    double progres =
        halamanSekarang / totalHalaman; // contohnya kalau 238/304 = 0.78
    int persen = (progres * 100)
        .round(); // hasilnya bisa dibulatin kayak gini 78

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(12),
        border: p.isDark ? Border.all(color: p.border, width: 0.8) : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sampul buku untuk sementara kotak abu-abu
          Container(width: 56, height: 76, color: p.inset),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      AppStrings.t('BUKU AKTIF', 'ACTIVE CODEX'),
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 0.8,
                        color: p.muted,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$persen%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: p.ink,
                      ),
                    ),
                  ],
                ),
                Text(judulBuku, style: AppTheme.serif(size: 20, color: p.ink)),
                Text(
                  '$penulis · $penerbit',
                  style: TextStyle(fontSize: 12, color: p.muted),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: progres,
                  minHeight: 4,
                  color: p.surfaceStrong,
                  backgroundColor: p.track,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      AppStrings.t(
                        'Halaman $halamanSekarang dari $totalHalaman',
                        'Page $halamanSekarang of $totalHalaman',
                      ),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: p.ink,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _estimasiSisaText,
                      style: TextStyle(fontSize: 12, color: p.muted),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
>>>>>>> front-end_calvin
}
