<<<<<<< HEAD
import 'package:material_ui/material_ui.dart';
=======
import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../services/app_settings.dart';
>>>>>>> front-end_calvin

/// Header brand TaleMark yang konsisten untuk digunakan di berbagai halaman (Home, Statistik, dsb).
/// Menampilkan logo TaleMark, teks nama aplikasi, dan tombol notifikasi dengan unread badge.
class TaleMarkHeader extends StatelessWidget {
  final VoidCallback? onNotificationTap;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  const TaleMarkHeader({
    super.key,
    this.onNotificationTap,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(16, 6, 16, 8),
  });

  @override
  Widget build(BuildContext context) {
    final p = AppSettings.of(context).palette;
    final kInk = p.ink;
    final kMuted = p.muted;

    return Padding(
      padding: padding,
      child: Row(
        children: [
          Image.asset(
            'assets/images/logo_talemark.png',
            height: 36,
            width: 36,
            fit: BoxFit.contain,
            color: p.isDark ? kInk : null,
            errorBuilder: (ctx, err, stack) => Icon(
              Icons.auto_stories_outlined,
              size: 26,
              color: kInk,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'TaleMark',
            style: TextStyle(
              fontFamily: 'Newsreader',
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: kInk,
            ),
          ),
          const Spacer(),
          trailing ??
              Stack(
                children: [
                  IconButton(
                    onPressed: () {
                      if (onNotificationTap != null) {
                        onNotificationTap!();
                      } else {
                        showTaleMarkNotifications(context);
                      }
                    },
                    icon: Icon(
                      Icons.notifications_none,
                      size: 24,
                      color: kMuted,
                    ),
                  ),
                  Positioned(
                    right: 10,
                    top: 8,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: kInk,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
        ],
      ),
    );
  }
}

/// Menampilkan bottom sheet notifikasi TaleMark
void showTaleMarkNotifications(BuildContext context) {
  final p = AppSettings.instance.palette;
  final kInk = p.ink;
  final kMuted = p.muted;
  final kChip = p.chip;

  showModalBottomSheet(
    context: context,
    backgroundColor: p.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.t('Notifikasi', 'Notifications'),
              style: TextStyle(
                fontFamily: 'Newsreader',
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: kInk,
              ),
            ),
            const SizedBox(height: 16),
            _notifItem(
              Icons.auto_stories,
              AppStrings.t(
                'Buku baru ditambahkan ke pustaka',
                'New book added to library',
              ),
              AppStrings.t('5 menit lalu', '5 minutes ago'),
              kChip,
              kInk,
              kMuted,
            ),
            _notifItem(
              Icons.timer,
              AppStrings.t(
                'Sesi membaca selesai: 45 menit',
                'Reading session completed: 45 minutes',
              ),
              AppStrings.t('1 jam lalu', '1 hour ago'),
              kChip,
              kInk,
              kMuted,
            ),
            _notifItem(
              Icons.star_border,
              AppStrings.t(
                'Rekomendasi baru berdasarkan bacaanmu',
                'New recommendations based on your reading',
              ),
              AppStrings.t('3 jam lalu', '3 hours ago'),
              kChip,
              kInk,
              kMuted,
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  AppStrings.t('Tutup', 'Close'),
                  style: TextStyle(
                    color: kMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _notifItem(
  IconData icon,
  String text,
  String time,
  Color chipColor,
  Color inkColor,
  Color mutedColor,
) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: chipColor,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 20, color: inkColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: inkColor,
                ),
              ),
              Text(
                time,
                style: TextStyle(fontSize: 12, color: mutedColor),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
