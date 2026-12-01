import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:test/database/database_helper.dart';
import 'package:test/database/auth_database.dart';
import 'package:test/pages/chat_detail_page.dart';
import 'package:test/widgets/skriva_dashboard_ui.dart';

class DetailBimbinganPage {
  static Future<void> open(BuildContext context, {int? slotId}) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      builder: (_) => _DetailBimbinganDialog(slotId: slotId),
    );
  }
}

class _DetailBimbinganDialog extends StatefulWidget {
  final int? slotId;

  const _DetailBimbinganDialog({this.slotId});

  @override
  State<_DetailBimbinganDialog> createState() =>
      _DetailBimbinganDialogState();
}

class _DetailBimbinganDialogState extends State<_DetailBimbinganDialog> {
  static const blue = SkrivaDashColors.blue;
  static const dark = SkrivaDashColors.dark;
  static const lime = SkrivaDashColors.lime;

  Map<String, Object?>? jadwal;
  bool loading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    muat();
  }

  // =====================================================
  // LOAD DATA
  // =====================================================

  Future<void> muat() async {
    try {
      final akun = await AuthDatabase.instance.sesiAktif();

      if (akun == null || akun['role'] != 'mahasiswa') {
        throw StateError('Silakan login sebagai mahasiswa.');
      }

      final db = await DatabaseHelper.instance.database;
      final mahasiswaId = akun['id'] as int;

      final rows = await db.rawQuery('''
        SELECT
          j.*,
          d.nama AS nama_dosen
        FROM skriva_slot_jadwal j
        JOIN skriva_akun d ON d.id = j.dosen_id
        JOIN skriva_pembimbing p
          ON p.dosen_id = j.dosen_id
          AND p.mahasiswa_id = j.mahasiswa_id
        WHERE j.mahasiswa_id = ?
          AND (? IS NULL OR j.id = ?)
        ORDER BY
          CASE
            WHEN j.status = 'Terjadwal' THEN 0
            WHEN j.status = 'Menunggu' THEN 1
            ELSE 2
          END,
          j.tanggal ASC,
          j.jam ASC
        LIMIT 1
      ''', [mahasiswaId, widget.slotId, widget.slotId]);

      if (!mounted) return;

      setState(() {
        jadwal = rows.isEmpty ? null : rows.first;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = '$e';
        loading = false;
      });
    }
  }

  // =====================================================
  // GLOSSY HELPERS
  // =====================================================

  /// Dekorasi kaca: gradasi putih transparan, border terang, bayangan lembut.
  BoxDecoration kaca({
    required double radius,
    Color? tint,
    double alpha = 0.78,
  }) {
    final warna = tint ?? Colors.white;

    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: alpha),
          warna.withValues(alpha: alpha * 0.55),
        ],
      ),
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.85),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: blue.withValues(alpha: 0.14),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  Color warnaStatus(String status) {
    switch (status) {
      case 'Selesai':
        return lime;
      case 'Terjadwal':
        return SkrivaDashColors.softBlue;
      case 'Menunggu':
        return SkrivaDashColors.peach;
      default:
        return const Color(0xFFE8EEF5);
    }
  }

  Widget statusBadge(String status) {
    final warna = warnaStatus(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.9),
            warna,
          ],
        ),
        border: Border.all(color: Colors.white, width: 1),
        boxShadow: [
          BoxShadow(
            color: warna.withValues(alpha: 0.5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        status.isEmpty ? '-' : status,
        style: const TextStyle(
          color: dark,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  /// Kotak ikon berkilau.
  Widget ikonKilau(IconData icon, {Color? warna}) {
    final base = warna ?? SkrivaDashColors.softBlue;

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.95),
            base,
          ],
        ),
        border: Border.all(color: Colors.white, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: blue.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, color: blue, size: 22),
    );
  }

  // =====================================================
  // INFO TILE
  // =====================================================

  Widget info(String label, String value, IconData icon) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(12),
      decoration: kaca(radius: 18),
      child: Row(
        children: [
          ikonKilau(icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: SkrivaDashColors.muted,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: dark,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget kotakPesan(String teks, Color tint) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: kaca(radius: 16, tint: tint, alpha: 0.7),
      child: Text(
        teks,
        style: const TextStyle(
          color: dark,
          fontSize: 12,
          height: 1.5,
        ),
      ),
    );
  }

  // =====================================================
  // GLOSSY BUTTON
  // =====================================================

  Widget tombolChat() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF8FC0F2),
            blue,
          ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.7),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: blue.withValues(alpha: 0.45),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: bukaChat,
          child: Stack(
            children: [
              // kilau di separuh atas tombol
              Positioned(
                left: 6,
                right: 6,
                top: 3,
                child: Container(
                  height: 18,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.45),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.chat_rounded, color: Colors.white, size: 19),
                    SizedBox(width: 8),
                    Text(
                      'Chat Dosen',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // OPEN CHAT
  // =====================================================

  void bukaChat() {
    final data = jadwal;
    if (data == null) return;

    final dosenId = data['dosen_id'] as int;
    final namaDosen = data['nama_dosen']?.toString() ?? '';

    // ambil navigator SEBELUM dialog ditutup
    final navigator = Navigator.of(context);

    navigator.pop();
    navigator.push(
      MaterialPageRoute(
        builder: (_) => ChatDetailPage(
          dosenId: dosenId,
          namaDosen: namaDosen,
        ),
      ),
    );
  }

  // =====================================================
  // UI
  // =====================================================

  @override
  Widget build(BuildContext context) {
    final data = jadwal;
    final status = data?['status']?.toString() ?? '';
    final bolehChat = status == 'Terjadwal' || status == 'Selesai';

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 24,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.92),
                  SkrivaDashColors.softBlue.withValues(alpha: 0.55),
                  Colors.white.withValues(alpha: 0.8),
                ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.9),
                width: 1.5,
              ),
            ),
            child: Stack(
              children: [
                // kilau besar di sudut kiri atas
                Positioned(
                  top: -60,
                  left: -40,
                  child: Container(
                    width: 190,
                    height: 190,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.75),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),

                SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: loading
                      ? const SizedBox(
                          height: 140,
                          child: Center(
                            child: CircularProgressIndicator(color: blue),
                          ),
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ---------- HEADER ----------
                            Row(
                              children: [
                                ikonKilau(
                                  Icons.event_available_rounded,
                                  warna: data == null
                                      ? SkrivaDashColors.softBlue
                                      : warnaStatus(status),
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Text(
                                    'Detail Bimbingan',
                                    style: TextStyle(
                                      color: dark,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            if (data != null) ...[
                              const SizedBox(height: 14),
                              statusBadge(status),
                            ],

                            const SizedBox(height: 18),

                            // ---------- ERROR / KOSONG ----------
                            if (errorMessage != null)
                              kotakPesan(
                                errorMessage!,
                                SkrivaDashColors.peach,
                              ),

                            if (data == null && errorMessage == null)
                              kotakPesan(
                                'Belum ada booking bimbingan untuk akun ini.',
                                SkrivaDashColors.softBlue,
                              ),

                            // ---------- DETAIL ----------
                            if (data != null) ...[
                              info(
                                'Dosen Pembimbing',
                                data['nama_dosen']?.toString() ?? '-',
                                Icons.person_rounded,
                              ),
                              info(
                                'Tanggal',
                                data['tanggal']?.toString() ?? '-',
                                Icons.calendar_month_rounded,
                              ),
                              info(
                                'Jam',
                                '${data['jam']} WIB',
                                Icons.access_time_rounded,
                              ),
                              info(
                                'Mode Bimbingan',
                                data['mode']?.toString() ?? '-',
                                Icons.location_on_rounded,
                              ),

                              const SizedBox(height: 4),

                              if (bolehChat) ...[
                                kotakPesan(
                                  'Jadwal bimbinganmu telah dikonfirmasi. '
                                  'Kamu bisa memulai konsultasi bersama '
                                  'dosen pembimbing melalui Chat.',
                                  lime,
                                ),
                                const SizedBox(height: 14),
                                tombolChat(),
                              ],

                              if (status == 'Menunggu')
                                kotakPesan(
                                  'Booking sedang menunggu persetujuan dosen.',
                                  SkrivaDashColors.peach,
                                ),
                            ],

                            const SizedBox(height: 6),

                            // ---------- TUTUP ----------
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text(
                                  'Tutup',
                                  style: TextStyle(
                                    color: blue,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}